import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:hive_exmaple/constants/text_style/text_style.dart';
import '../../model/item.dart';
import '../../constants/enums/yes_no.dart';
import 'full_screen_image/full_screen_image.dart';

class SingleListItem extends StatelessWidget {
  final Item item;
  final int itemKey;
  final Function editHandle;
  final Function deleteDialog;
  final Function deleteItem;
  const SingleListItem({
    super.key,
    required this.item,
    required this.itemKey,
    required this.editHandle,
    required this.deleteDialog,
    required this.deleteItem,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey(itemKey),
      confirmDismiss: (_) async {
        final result = await showDialog<YesNo>(
          context: context,
          builder: (_) => CupertinoAlertDialog(
            title: const Text('Are you sure?'),
            content: Text('Delete ${item.title}?'),
            actions: [
              CupertinoDialogAction(
                onPressed: () => deleteItem(key: itemKey),
                child: const Text('Yes'),
              ),
              CupertinoDialogAction(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Dismiss'),
              ),
            ],
          ),
        );
      },
      onDismissed: (_) => deleteItem(key: itemKey),
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      child: GestureDetector(
        onLongPress: () {
          _showActionSheet(context);
        },
        child: ListTile(
          trailing: item.image != null
              ? GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            FullScreenImageScreen(imagePath: item.image!),
                      ),
                    );
                  },
                  child: CircleAvatar(
                    radius: 25,
                    backgroundImage: FileImage(File(item.image!)),
                  ),
                )
              : null,
          title: Text(item.title, style: AppTextStyles.bodyRegular),
          subtitle: Text(item.subtitle),
        ),
      ),
    );
  }

  // Show an action sheet for editing and deleting
  void _showActionSheet(BuildContext context) {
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
              Navigator.pop(context);
              deleteDialog(key: itemKey);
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
