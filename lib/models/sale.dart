import '../core/constants/app_constants.dart';

class Sale {
  final int? id;
  final String customerName;
  final String bikeModel;
  final int quantity;
  final double purchaseRate;
  final double sellingRate;
  final double paidAmount;
  final String paymentType;
  final DateTime saleDate;

  Sale({
    this.id,
    required this.customerName,
    required this.bikeModel,
    required this.quantity,
    required this.purchaseRate,
    required this.sellingRate,
    required this.paidAmount,
    required this.paymentType,
    required this.saleDate,
  });

  List<String> get paymentTypes => AppConstants.paymentTypes;

  double get total => quantity * sellingRate;
  double get remaining => total - paidAmount;
  double get profit => (sellingRate - purchaseRate) * quantity;

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'customer_name': customerName,
      'bike_model': bikeModel,
      'quantity': quantity,
      'purchase_rate': purchaseRate,
      'selling_rate': sellingRate,
      'paid_amount': paidAmount,
      'payment_type': paymentType,
      'sale_date': saleDate.toIso8601String(),
    };
  }

  factory Sale.fromMap(Map<String, dynamic> map) {
    return Sale(
      id: map['id'] != null ? int.parse(map['id'].toString()) : null,
      customerName: map['customer_name'].toString(),
      bikeModel: map['bike_model'].toString(),
      quantity: int.parse(map['quantity'].toString()),
      purchaseRate: double.parse(map['purchase_rate'].toString()),
      sellingRate: double.parse(map['selling_rate'].toString()),
      paidAmount: double.parse(map['paid_amount'].toString()),
      paymentType: map['payment_type'].toString(),
      saleDate: DateTime.parse(map['sale_date'].toString()),
    );
  }

  Sale copyWith({
    int? id,
    String? customerName,
    String? bikeModel,
    int? quantity,
    double? purchaseRate,
    double? sellingRate,
    double? paidAmount,
    String? paymentType,
    DateTime? saleDate,
  }) {
    return Sale(
      id: id ?? this.id,
      customerName: customerName ?? this.customerName,
      bikeModel: bikeModel ?? this.bikeModel,
      quantity: quantity ?? this.quantity,
      purchaseRate: purchaseRate ?? this.purchaseRate,
      sellingRate: sellingRate ?? this.sellingRate,
      paidAmount: paidAmount ?? this.paidAmount,
      paymentType: paymentType ?? this.paymentType,
      saleDate: saleDate ?? this.saleDate,
    );
  }
}

class MonthlySummary {
  final String monthYear;
  final int year;
  final int month;
  final double totalSales;
  final double totalProfit;
  final int totalSalesCount;

  MonthlySummary({
    required this.monthYear,
    required this.year,
    required this.month,
    required this.totalSales,
    required this.totalProfit,
    required this.totalSalesCount,
  });

  factory MonthlySummary.fromMap(Map<String, dynamic> map) {
    return MonthlySummary(
      monthYear: map['month_year'] as String,
      year: map['year'] as int,
      month: map['month'] as int,
      totalSales: (map['total_sales'] as num).toDouble(),
      totalProfit: (map['total_profit'] as num).toDouble(),
      totalSalesCount: map['total_sales_count'] as int,
    );
  }

  String get monthName {
    final months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return months[month - 1];
  }
}
