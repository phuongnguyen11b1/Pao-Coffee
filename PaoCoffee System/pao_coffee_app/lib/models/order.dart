class Order {
  final int orderID;
  final int tableID;
  final String customerName;
  final String customerPhone;
  final String notes;
  final String status;
  final String orderType;
  final DateTime createdAt;
  final DateTime? confirmedAt;
  final DateTime? processedAt;
  final DateTime? servedAt;
  final DateTime? paidAt;
  final List<OrderDetail> orderDetails;

  Order({
    required this.orderID,
    required this.tableID,
    required this.customerName,
    required this.customerPhone,
    required this.notes,
    required this.status,
    required this.orderType,
    required this.createdAt,
    this.confirmedAt,
    this.processedAt,
    this.servedAt,
    this.paidAt,
    required this.orderDetails,
  });

  Order copyWith({
    int? orderID,
    int? tableID,
    String? customerName,
    String? customerPhone,
    String? notes,
    String? status,
    String? orderType,
    DateTime? createdAt,
    DateTime? confirmedAt,
    DateTime? processedAt,
    DateTime? servedAt,
    DateTime? paidAt,
    List<OrderDetail>? orderDetails,
  }) {
    return Order(
      orderID: orderID ?? this.orderID,
      tableID: tableID ?? this.tableID,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      notes: notes ?? this.notes,
      status: status ?? this.status,
      orderType: orderType ?? this.orderType,
      createdAt: createdAt ?? this.createdAt,
      confirmedAt: confirmedAt ?? this.confirmedAt,
      processedAt: processedAt ?? this.processedAt,
      servedAt: servedAt ?? this.servedAt,
      paidAt: paidAt ?? this.paidAt,
      orderDetails: orderDetails ?? this.orderDetails,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'orderID': orderID,
      'tableID': tableID,
      'customerName': customerName,
      'customerPhone': customerPhone,
      'notes': notes,
      'status': status,
      'orderType': orderType,
      'createdAt': createdAt.toIso8601String(),
      'confirmedAt': confirmedAt?.toIso8601String(),
      'processedAt': processedAt?.toIso8601String(),
      'servedAt': servedAt?.toIso8601String(),
      'paidAt': paidAt?.toIso8601String(),
      'orderDetails': orderDetails.map((detail) => detail.toJson()).toList(),
    };
  }

  factory Order.fromJson(Map<String, dynamic> json) {
    DateTime? parseTime(dynamic val) {
      if (val == null) return null;
      try {
        return DateTime.parse(val);
      } catch (_) {
        return null;
      }
    }

    return Order(
      orderID: json['orderID'] ?? json['OrderID'],
      tableID: json['tableID'] ?? json['TableID'],
      customerName: json['customerName'] ?? json['CustomerName'] ?? '',
      customerPhone: json['customerPhone'] ?? json['CustomerPhone'] ?? '',
      notes: json['notes'] ?? json['Notes'] ?? '',
      status: json['status'] ?? json['Status'] ?? '',
      orderType: json['orderType'] ?? json['OrderType'] ?? '',
      createdAt: DateTime.parse(json['createdAt'] ?? json['CreatedAt']),
      confirmedAt: parseTime(json['confirmedAt'] ?? json['ConfirmedAt']),
      processedAt: parseTime(json['processedAt'] ?? json['ProcessedAt']),
      servedAt: parseTime(json['servedAt'] ?? json['ServedAt']),
      paidAt: parseTime(json['paidAt'] ?? json['PaidAt']),
      orderDetails: (json['orderDetails'] ?? json['OrderDetails'] ?? [])
          .map<OrderDetail>((d) => OrderDetail.fromJson(d))
          .toList(),
    );
  }
}

class OrderDetail {
  final int detailID;
  final int productID;
  final int quantity;
  final double price;
  final String notes;
  final String productName;
  final String productImageUrl;

  OrderDetail({
    required this.detailID,
    required this.productID,
    required this.quantity,
    required this.price,
    required this.notes,
    required this.productName,
    required this.productImageUrl,
  });

  Map<String, dynamic> toJson() {
    return {
      'detailID': detailID,
      'productID': productID,
      'quantity': quantity,
      'price': price,
      'notes': notes,
      'productName': productName,
      'productImageUrl': productImageUrl,
    };
  }

  factory OrderDetail.fromJson(Map<String, dynamic> json) {
    return OrderDetail(
      detailID: json['detailID'] ?? json['DetailID'],
      productID: json['productID'] ?? json['ProductID'],
      quantity: json['quantity'] ?? json['Quantity'],
      price: (json['price'] ?? json['Price'] ?? 0).toDouble(),
      notes: json['notes'] ?? json['Notes'] ?? '',
      productName: json['productName'] ?? json['ProductName'] ?? '',
      productImageUrl: json['productImageUrl'] ?? json['ProductImageUrl'] ?? '',
    );
  }
}
