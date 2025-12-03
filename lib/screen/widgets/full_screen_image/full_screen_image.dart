import 'dart:io';
import 'package:flutter/material.dart';
import 'package:hive_exmaple/constants/text_style/text_style.dart';
import 'package:hive_exmaple/utils/color.dart';

// full screen image viewer with zoom and pan functionality
class FullScreenImageScreen extends StatelessWidget {
  final String imagePath;

  const FullScreenImageScreen({super.key, required this.imagePath});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.secondaryColor,
      appBar: AppBar(
        backgroundColor: AppColor.primaryColor,
        centerTitle: true,
        title: Text('Full Screen Image', style: AppTextStyles.headline1),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      // display image with zoom and pan functionality
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Center(
          child: InteractiveViewer(
            panEnabled: true,
            minScale: 0.5,
            maxScale: 4.0,
            child: Image.file(File(imagePath), fit: BoxFit.cover),
          ),
        ),
      ),
    );
  }
}
