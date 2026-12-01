import 'package:equatable/equatable.dart';

class ToolItem extends Equatable {
  final String id;
  final String ownerId;
  final String ownerName;
  final String ownerPhone;
  final String name;
  final String description;
  final String imageUrl;
  final double pricePerDay;
  final int quantityAvailable;
  final DateTime? createdAt;

  const ToolItem({
    required this.id,
    required this.ownerId,
    required this.ownerName,
    required this.ownerPhone,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.pricePerDay,
    required this.quantityAvailable,
    this.createdAt,
  });

  @override
  List<Object?> get props => [
        id, ownerId, ownerName, ownerPhone, name, description, imageUrl,
        pricePerDay, quantityAvailable, createdAt,
      ];
}

/// "50" instead of "50.0", "12.50" for fractions.
String formatPrice(double v) =>
    v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(2);