import 'package:flutter/material.dart';
import 'package:hive_exmaple/controller/controller.dart';
import 'package:hive_exmaple/screen/widgets/are_you_sure.dart';
import 'package:hive_exmaple/screen/widgets/single_list_tile.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:hive_exmaple/model/item.dart';
import '../constants/enums/status.dart';
import '../constants/string_constants.dart';
import 'widgets/toast.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final _formKey = GlobalKey<FormState>();
  final title = TextEditingController();
  final quantity = TextEditingController();
  final editTitle = TextEditingController();
  final editQuantity = TextEditingController();

  //Declare the controller as 'late'
  late final HiveController hiveController;
  bool isCreate = true;
  int? editKey;
  // This function will be passed to the controller. It can be empty.
  void _fetchData() {
    setState(() {});
  }

  @override
  void initState() {
    super.initState();
    //Initialize the controller here, where 'context' is available.
    hiveController = HiveController(
      context: context,
      fetchDataFunction: _fetchData,
    );
  }

  @override
  void dispose() {
    title.dispose();
    quantity.dispose();
    editTitle.dispose();
    editQuantity.dispose();
    super.dispose();
  }

  // Submit function for creating or updating an item
  void submit() {
    FocusScope.of(context).unfocus();
    final valid = _formKey.currentState!.validate();

    if (!valid) {
      return;
    }

    final item = Item(title: title.text, quantity: int.parse(quantity.text));

    if (isCreate) {
      hiveController.createItem(item: item);
      // toastInfo is defined in toast.dart, this call is correct
      toastInfo(msg: 'Successfully saved item', status: Status.success);
    } else {
      hiveController.editItem(item: item, itemKey: editKey!);
      toastInfo(msg: 'Successfully updated item', status: Status.success);
    }

    // Reset state after submission
    resettingData();
  }

  // Reset form and state
  void resettingData() {
    setState(() {
      title.clear();
      quantity.clear();
      editKey = null;
      isCreate = true;
    });
  }

  // Prepare form for editing
  void editHandle({required Item item, required int key}) {
    setState(() {
      title.text = item.title;
      quantity.text = item.quantity.toString();
      editKey = key;
      isCreate = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    // The line `hiveController.context = context;` is removed from here.

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.brown.shade400,
        centerTitle: true,
        title: const Text(
          'My Todo',
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          // Clear all items button
          IconButton(
            icon: const Icon(Icons.clear_all, color: Colors.white),
            onPressed: () {
              // The areYouSureDialog is likely defined in are_you_sure_dialog.dart
              areYouSureDialog(
                context: context,
                title: 'Clear Items',
                content: 'Are you sure you want to clear all items?',
                action: () => hiveController.clearItems(),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // The main list of items from Hive
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: Hive.box(StringConstants.hiveBox).listenable(),
              builder: (context, Box box, _) {
                if (box.isEmpty) {
                  return const Center(child: Text('Items are empty'));
                }
                return ListView.builder(
                  itemCount: box.length,
                  itemBuilder: (context, index) {
                    final itemKey = box.keyAt(index);
                    final itemMap = box.get(itemKey);
                    //final item = box.get(itemKey) as Item;
                    final item = Item.fromMap(Map<String, dynamic>.from(itemMap));
                    return Container(
                      margin: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: Colors.brown.shade100,
                        borderRadius: BorderRadius.circular(
                          5,
                        ),
                      ),
                      child: SingleListItem(
                        item: item,
                        itemKey: itemKey,
                        editHandle: editHandle,
                        // Pass the required delete functions
                        deleteDialog: ({required int key}) => areYouSureDialog(
                          context: context,
                          title: 'Delete Item',
                          content:
                              'Are you sure you want to delete ${item.title}?',
                          action: () => hiveController.deleteItem(key: key),
                        ),
                        deleteItem: ({required int key}) =>
                            hiveController.deleteItem(key: key),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          // The input form at the bottom
          Padding(
            padding: const EdgeInsets.all(15.0),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: title,
                    decoration: const InputDecoration(
                      labelText: 'Enter Title',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) =>
                        value!.isEmpty ? 'Title is required' : null,
                  ),
                  const SizedBox(height: 15),
                  TextFormField(
                    controller: quantity,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Enter Quantity',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value!.isEmpty) {
                        return 'Quantity is required';
                      }
                      if (int.tryParse(value) == null) {
                        return 'Please enter a valid number';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 15),
                  // Submit Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.brown.shade400,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(
                        isCreate ? 'Submit' : 'Update',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
