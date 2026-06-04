class Order {
  final int? id;
  final String date;
  final double totalAmount;
  final String status;

  Order({
    this.id,
    required this.date,
    required this.totalAmount,
    required this.status,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date,
      'totalAmount': totalAmount,
      'status': status,
    };
  }

  factory Order.fromMap(Map<String, dynamic> map) {
    return Order(
      id: map['id'],
      date: map['date'],
      totalAmount: (map['totalAmount'] as num).toDouble(),
      status: map['status'],
    );
  }
}
