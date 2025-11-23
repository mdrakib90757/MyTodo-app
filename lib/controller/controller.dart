import 'package:flutter/material.dart';
import 'package:hive_exmaple/constants/string_constants.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../constants/enums/status.dart';
import '../model/item.dart';
import '../screen/widgets/toast.dart';

class HiveController {
  final BuildContext context;
  final Function fetchDataFunction;

  HiveController({required this.context, required this.fetchDataFunction});

  final hiveBox = Hive.box(StringConstants.hiveBox);

  // Fetch all items from Hive
  List<Map<String, dynamic>> fetchData() {
    return hiveBox.keys
        .map((key) {
          final item = hiveBox.get(key);
          return {
            'key': key,
            'title': item['title'],
            'quantity': item['quantity'],
          };
        })
        .toList()
        .reversed
        .toList();
  }

  Future<void> createItem({required Item item}) async {
    try {
      await hiveBox.add(item.toMap());
      toastInfo(msg: 'Item saved successfully', status: Status.success);
      fetchDataFunction();
    } catch (e) {
      toastInfo(msg: 'Failed to create item', status: Status.error);
    }
  }

  Future<void> editItem({required Item item, required int itemKey}) async {
    try {
      hiveBox.put(itemKey, item.toMap());
      //afterAction('edited');
      toastInfo(msg: 'Item edited successfully', status: Status.success);
      fetchDataFunction();
    } catch (e) {
      toastInfo(msg: 'Failed to edit item', status: Status.error);
    }
  }

  Future<void> deleteItem({required int key, bool shouldPop = true}) async {
    try {
      await hiveBox.delete(key);
      toastInfo(msg: 'Item deleted successfully', status: Status.success);
      fetchDataFunction();
      if (shouldPop) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      toastInfo(msg: 'Failed to delete item', status: Status.error);
    }
  }

  Future<void> clearItems() async {
    try {
      await hiveBox.clear();
      afterAction('cleared');
    } catch (e) {
      toastInfo(msg: 'Failed to clear items', status: Status.error);
    }
  }

  void afterAction(String keyword) {
    toastInfo(msg: 'Item $keyword successfully', status: Status.success);
    fetchDataFunction(); // Refresh UI
    Navigator.of(context).pop(); // Close modals
  }
}
