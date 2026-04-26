class Payment {
  final int? id;
  final int saleId;
  final double amount;
  final String paymentType;
  final DateTime paymentDate;

  Payment({
    this.id,
    required this.saleId,
    required this.amount,
    required this.paymentType,
    required this.paymentDate,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'sale_id': saleId,
      'amount': amount,
      'payment_type': paymentType,
      'payment_date': paymentDate.toIso8601String(),
    };
  }

  factory Payment.fromMap(Map<String, dynamic> map) {
    return Payment(
      id: map['id'] != null ? int.parse(map['id'].toString()) : null,
      saleId: int.parse(map['sale_id'].toString()),
      amount: double.parse(map['amount'].toString()),
      paymentType: map['payment_type'].toString(),
      paymentDate: DateTime.parse(map['payment_date'].toString()),
    );
  }
}
