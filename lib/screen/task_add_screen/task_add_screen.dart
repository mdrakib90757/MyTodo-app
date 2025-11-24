import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:hive_exmaple/constants/enums/status.dart';
import 'package:hive_exmaple/constants/string_constants.dart';
import 'package:hive_exmaple/constants/text_style/text_style.dart'
    show AppTextStyles;
import 'package:hive_exmaple/controller/task_controller.dart';
import 'package:hive_exmaple/model/item.dart';
import 'package:hive_exmaple/screen/widgets/are_you_sure.dart';
import 'package:hive_exmaple/screen/widgets/toast.dart';
import 'package:hive_exmaple/utils/color.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:image_picker/image_picker.dart';

import '../../constants/enums/yes_no.dart';
import '../widgets/full_screen_image/full_screen_image.dart';

class TaskAddScreen extends StatefulWidget {
  const TaskAddScreen({super.key});

  @override
  State<TaskAddScreen> createState() => _TaskAddScreenState();
}

class _TaskAddScreenState extends State<TaskAddScreen> {
  final _formKey = GlobalKey<FormState>();
  final title = TextEditingController();
  final quantity = TextEditingController();
  final editTitle = TextEditingController();
  final editQuantity = TextEditingController();
  String? _selectedImagePath;

  //Declare the controller as 'late'
  late final TaskController hiveController;

  bool isCreate = true;
  int? editKey;
  // This function will be passed to the controller. It can be empty.
  void _fetchData() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void initState() {
    super.initState();
    hiveController = TaskController(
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
      toastInfo(msg: 'Successfully saved item', status: Status.success);
    } else {
      hiveController.editItem(item: item, itemKey: editKey!);
      toastInfo(msg: 'Successfully updated item', status: Status.success);
    }
    Navigator.of(context).pop();
    resettingData();
  }

  // Reset form and state
  void resettingData() {
    setState(() {
      title.clear();
      quantity.clear();
      editKey = null;
      isCreate = true;
      _selectedImagePath = null;
    });
  }

  // Prepare form for editing
  void editHandle({required Item item, required int key}) {
    setState(() {
      title.text = item.title;
      quantity.text = item.subtitle;
      editKey = key;
      isCreate = false;
      _selectedImagePath = item.image;
    });

    _showModernBottomSheet();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: Icon(Icons.arrow_back, color: AppColor.white),
        ),
        backgroundColor: AppColor.primaryColor,
        centerTitle: true,
        title: Text("My Task", style: AppTextStyles.headline1),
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
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          resettingData();
          _showModernBottomSheet();
        },
        backgroundColor: AppColor.primaryColor,
        child: Icon(Icons.add, color: AppColor.white, weight: 5),
      ),

      body: Column(
        children: [
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: Hive.box(
                StringConstants.taskHiveBox,
              ).listenable(),
              builder: (context, Box box, _) {
                if (box.isEmpty) {
                  return const Center(child: Text('No tasks found. Add one!'));
                }
                return ListView.builder(
                  itemCount: box.length,
                  itemBuilder: (context, index) {
                    final itemKey = box.keyAt(index);
                    final itemMap = box.get(itemKey);
                    final item = Item.fromMap(
                      Map<String, dynamic>.from(itemMap),
                    );
                    return Dismissible(
                      key: ValueKey(itemKey),
                      confirmDismiss: (_) async {
                        return await showCupertinoDialog<bool>(
                          context: context,
                          builder: (_) => CupertinoAlertDialog(
                            title: const Text('Are you sure?'),
                            content: Text('Delete ${item.title}?'),
                            actions: [
                              CupertinoDialogAction(
                                isDestructiveAction: false,
                                onPressed: () {
                                  Navigator.of(context).pop(true);
                                },
                                child: const Text('Yes'),
                              ),
                              CupertinoDialogAction(
                                isDefaultAction: true,
                                onPressed: () {
                                  Navigator.of(context).pop(false);
                                },
                                child: const Text('Dismiss'),
                              ),
                            ],
                          ),
                        );
                      },
                      onDismissed: (_) {
                        hiveController.deleteItem(key: itemKey);
                      },
                      background: Container(
                        color: Colors.red,
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      child: Container(
                        margin: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: Colors.brown.shade100,
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: GestureDetector(
                          onLongPress: () {
                            _showActionSheet(
                              context,
                              item: item,
                              itemKey: itemKey,
                            );
                          },
                          child: ListTile(
                            title: Text(
                              item.title,
                              style: AppTextStyles.bodyRegular,
                            ),
                            subtitle: Text(item.subtitle),
                            trailing: item.image != null
                                ? GestureDetector(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              FullScreenImageScreen(
                                                imagePath: item.image!,
                                              ),
                                        ),
                                      );
                                    },
                                    child: CircleAvatar(
                                      radius: 25,
                                      backgroundImage: FileImage(
                                        File(item.image!),
                                      ),
                                    ),
                                  )
                                : null,
                          ),
                        ),

                        // SingleListItem(
                        //   item: item,
                        //   itemKey: itemKey,
                        //   editHandle: editHandle,
                        //   deleteDialog: ({required int key}) => areYouSureDialog(
                        //     context: context,
                        //     title: 'Delete Item',
                        //     content:
                        //         'Are you sure you want to delete ${item.title}?',
                        //     action: () => hiveController.deleteItem(key: key),
                        //   ),
                        //   deleteItem: ({required int key}) =>
                        //       hiveController.deleteItem(key: key),
                        // ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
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
            // image picker function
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
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextFormField(
                          controller: title,
                          decoration: const InputDecoration(
                            labelText: 'Enter Task Title',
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
                            labelText: 'Enter Task Subtitle',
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
                              isCreate ? 'Task Submit' : 'Task Update',
                              style: AppTextStyles.button,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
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

  // Show an action sheet for editing and deleting
  void _showActionSheet(
    BuildContext context, {
    required Item item,
    required int itemKey,
  }) {
    showCupertinoModalPopup(
      context: context,
      builder: (BuildContext context) => CupertinoActionSheet(
        title: Text(item.title),
        message: const Text('Choose an option'),
        actions: <CupertinoActionSheetAction>[
          CupertinoActionSheetAction(
            child: const Text('Edit', style: TextStyle(fontSize: 18)),
            onPressed: () {
              Navigator.pop(context);
              editHandle(item: item, key: itemKey);
            },
          ),
          CupertinoActionSheetAction(
            isDestructiveAction: true,
            child: const Text('Delete', style: TextStyle(fontSize: 18)),
            onPressed: () {
              //Navigator.pop(context);
              hiveController.deleteItem(key: itemKey);
            },
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          child: const Text('Cancel', style: TextStyle(fontSize: 18)),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
    );
  }
}
