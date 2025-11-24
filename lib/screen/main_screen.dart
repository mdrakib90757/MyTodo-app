import 'dart:io';
import 'package:flutter/material.dart';
import 'package:hive_exmaple/constants/text_style/text_style.dart';
import 'package:hive_exmaple/controller/controller.dart';
import 'package:hive_exmaple/screen/task_add_screen/task_add_screen.dart';
import 'package:hive_exmaple/screen/widgets/are_you_sure.dart';
import 'package:hive_exmaple/screen/widgets/single_list_tile.dart';
import 'package:hive_exmaple/utils/color.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:hive_exmaple/model/item.dart';
import 'package:image_picker/image_picker.dart';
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
  String? _selectedImagePath;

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
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) {
      return;
    }

    final item = Item(
      title: title.text,
      subtitle: quantity.text,
      image: _selectedImagePath,
    );

    if (isCreate) {
      hiveController.createItem(item: item);
      // toastInfo is defined in toast.dart, this call is correct
      toastInfo(msg: 'Successfully saved item', status: Status.success);
    } else {
      hiveController.editItem(item: item, itemKey: editKey!);
      toastInfo(msg: 'Successfully updated item', status: Status.success);
    }

    Navigator.of(context).pop();
    // Reset state after submission
    resettingData();
  }

  // Reset form and state
  void resettingData() {
    setState(() {
      title.clear();
      quantity.clear();
      _selectedImagePath = null;
      editKey = null;
      isCreate = true;
    });
  }

  // Prepare form for editing
  void editHandle({required Item item, required int key}) {
    setState(() {
      title.text = item.title;
      quantity.text = item.subtitle;
      _selectedImagePath = item.image;
      editKey = key;
      isCreate = false;
    });
    _showModernBottomSheet();
  }

  @override
  Widget build(BuildContext context) {
    // The line `hiveController.context = context;` is removed from here.

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.primaryColor,
        centerTitle: true,
        title: const Text('My Todo', style: AppTextStyles.headline1),
        actions: [
          //
          IconButton(
            icon: const Icon(Icons.add_task_outlined, color: Colors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => TaskAddScreen()),
              );
            },
          ),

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
                    final item = Item.fromMap(
                      Map<String, dynamic>.from(itemMap),
                    );
                    return Container(
                      margin: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: AppColor.secondaryColor,
                        borderRadius: BorderRadius.circular(5),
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
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          resettingData();
          _showModernBottomSheet();
        },
        backgroundColor: AppColor.primaryColor,
        child: Icon(Icons.add, color: AppColor.white, weight: 5),
      ),
    );
  }

  // Show a modern bottom sheet
  void _showModernBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            Future<void> _pickImageInModal() async {
              final ImagePicker _picker = ImagePicker();
              final XFile? image = await _picker.pickImage(
                source: ImageSource.gallery,
              );

              if (image != null) {
                setModalState(() {
                  _selectedImagePath = image.path;
                });
              }
            }

            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom + 30,
                left: 12,
                right: 12,
              ),
              child: Container(
                padding: const EdgeInsets.all(20.0),
                decoration: BoxDecoration(
                  color: AppColor.secondaryColor,
                  borderRadius: BorderRadius.all(Radius.circular(10.0)),
                ),
                child: Form(
                  key: _formKey,
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        TextFormField(
                          controller: title,
                          decoration: const InputDecoration(
                            labelText: 'Enter Title',
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Title is required';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 15),
                        TextFormField(
                          controller: quantity,
                          decoration: const InputDecoration(
                            labelText: 'Enter subtitle',
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Subtitle is required';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 15),
                        Container(
                          width: double.infinity,
                          height: 150,
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey),
                            borderRadius: BorderRadius.circular(5),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: _selectedImagePath == null
                              ? Center(
                                  child: TextButton.icon(
                                    icon: const Icon(Icons.image),
                                    label: const Text('Select Image'),
                                    onPressed: _pickImageInModal,
                                  ),
                                )
                              : GestureDetector(
                                  onTap: _pickImageInModal,
                                  child: InteractiveViewer(
                                    panEnabled: true,
                                    boundaryMargin: const EdgeInsets.all(
                                      double.infinity,
                                    ),
                                    minScale: 0.8,
                                    maxScale: 5,
                                    child: Image.file(
                                      File(_selectedImagePath!),
                                      fit: BoxFit.cover,
                                      // width: double.infinity,
                                      // height: double.infinity,
                                    ),
                                  ),
                                ),
                        ),
                        const SizedBox(height: 15),

                        // Submit Button
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: submit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColor.primaryColor,
                              padding: const EdgeInsets.symmetric(vertical: 15),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: Text(
                              isCreate ? 'Submit' : 'Update',
                              style: AppTextStyles.button,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
