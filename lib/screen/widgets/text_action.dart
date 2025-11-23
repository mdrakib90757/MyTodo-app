import 'package:flutter/material.dart';
import '../../constants/enums/yes_no.dart';

Widget textAction(String text, YesNo value, BuildContext context) {
  return TextButton(
    child: Text(text),
    onPressed: () {
      Navigator.of(context).pop(value);
    },
  );
}
