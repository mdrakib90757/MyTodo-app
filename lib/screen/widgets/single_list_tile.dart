import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../model/item.dart';
import '../../constants/enums/yes_no.dart';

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
      child: ListTile(
        title: Text(item.title),
        subtitle: Text(item.quantity.toString()),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              onPressed: () => editHandle(item: item, key: itemKey),
              icon: const Icon(Icons.edit),
            ),
            IconButton(
              onPressed: () => deleteDialog(key: itemKey),
              icon: const Icon(Icons.delete),
            ),
          ],
        ),
      ),
    );
  }
}
