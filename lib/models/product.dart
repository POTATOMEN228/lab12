import 'package:equatable/equatable.dart';

class Product extends Equatable {
  final String id;
  final String title;
  final double price;
  final String category;
  final String iconName;

  const Product({
    required this.id,
    required this.title,
    required this.price,
    required this.category,
    this.iconName = 'shopping_bag',
  });

  @override
  List<Object?> get props => [id, title, price, category, iconName];
}
