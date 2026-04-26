import '../core/constants/app_constants.dart';

class BikeStock {
  final int? id;
  final String bikeModel;
  final String color;
  final int quantity;
  final double purchaseRate;
  final DateTime arrivalDate;

  BikeStock({
    this.id,
    required this.bikeModel,
    required this.color,
    required this.quantity,
    required this.purchaseRate,
    required this.arrivalDate,
  });

  List<String> get bikeModels => AppConstants.bikeModels;

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'bike_model': bikeModel,
      'color': color,
      'quantity': quantity,
      'purchase_rate': purchaseRate,
      'arrival_date': arrivalDate.toIso8601String(),
    };
  }

  factory BikeStock.fromMap(Map<String, dynamic> map) {
    return BikeStock(
      id: map['id'] != null ? int.parse(map['id'].toString()) : null,
      bikeModel: map['bike_model'].toString(),
      color: map['color']?.toString() ?? 'Standard',
      quantity: int.parse(map['quantity'].toString()),
      purchaseRate: double.parse(map['purchase_rate'].toString()),
      arrivalDate: DateTime.parse(map['arrival_date'].toString()),
    );
  }

  BikeStock copyWith({
    int? id,
    String? bikeModel,
    String? color,
    int? quantity,
    double? purchaseRate,
    DateTime? arrivalDate,
  }) {
    return BikeStock(
      id: id ?? this.id,
      bikeModel: bikeModel ?? this.bikeModel,
      color: color ?? this.color,
      quantity: quantity ?? this.quantity,
      purchaseRate: purchaseRate ?? this.purchaseRate,
      arrivalDate: arrivalDate ?? this.arrivalDate,
    );
  }
}
