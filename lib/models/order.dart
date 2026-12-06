class Order {
  final int id;
  final String customerName;
  final String phone;
  final String address;
  final double total;
  final String paymentMethod;
  final String status;
  final String createdAt;

  Order({
    required this.id,
    required this.customerName,
    required this.phone,
    required this.address,
    required this.total,
    required this.paymentMethod,
    required this.status,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'customerName': customerName,
      'phone': phone,
      'address': address,
      'total': total,
      'paymentMethod': paymentMethod,
      'status': status,
      'createdAt': createdAt,
    };
  }

  factory Order.fromMap(Map<String, dynamic> map) {
    return Order(
      id: map['id'] as int,
      customerName: map['customerName'] as String,
      phone: map['phone'] as String,
      address: map['address'] as String,
      total: (map['total'] as num).toDouble(),
      paymentMethod: map['paymentMethod'] as String,
      status: map['status'] as String,
      createdAt: map['createdAt'] as String,
    );
  }
}