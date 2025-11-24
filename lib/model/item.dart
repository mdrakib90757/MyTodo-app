import 'package:equatable/equatable.dart';

class Item extends Equatable {
  final String title;
  final String subtitle;
  final String? image;

  const Item({required this.title, required this.subtitle, this.image});

  @override
  List<Object> get props => [title, subtitle];

  // Convert Item to Map for Hive storage
  Map<String, dynamic> toMap() {
    return {'title': title, 'subtitle': subtitle, 'imagePath': image};
  }

  // Create Item from Map
  factory Item.fromMap(Map<String, dynamic> map) {
    return Item(
      title: map['title'] ?? 'No Title',
      subtitle: (map['subtitle'] ?? map['quantity']?.toString() ?? '0'),
      image: map['imagePath'],
    );
  }
}
