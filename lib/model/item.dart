import 'package:equatable/equatable.dart';


class Item extends Equatable {
  final String title;
  final int quantity;

  const Item({required this.title, required this.quantity});

  @override
  List<Object> get props => [title, quantity];

  // Convert Item to Map for Hive storage
  Map<String, dynamic> toMap() {
    return {'title': title, 'quantity': quantity};
  }

  // Create Item from Map
  factory Item.fromMap(Map<String, dynamic> map) {
    return Item(title: map['title'], quantity: map['quantity']);
  }
}
