class TableModel {
  final int tableID; // Mã định danh bàn
  final String name; // Tên bàn
  final String location; // Vị trí: Tầng 1, Tầng 2, Take away
  final String qrCode; // Mã QR
  final String status; // Trạng thái bàn
  final String createdAt; // Thời gian tạo bàn
  final List<dynamic> orders; // Danh sách đơn hàng

  TableModel({
    required this.tableID,
    required this.name,
    required this.location,
    required this.qrCode,
    this.status = "Available",
    this.createdAt = "",
    this.orders = const [],
  });

  // Chuyển từ JSON sang TableModel
  factory TableModel.fromJson(Map<String, dynamic> json) {
    return TableModel(
      tableID: json['tableID'] is int
          ? json['tableID']
          : int.tryParse(json['tableID'].toString()) ?? 0,
      name: json['name'] ?? '',
      location: json['location'] ?? '',
      qrCode: json['qrCode'] ?? '',
      status: json['status'] ?? 'Available',
      createdAt: json['createdAt'] ?? '',
      orders: json['orders'] ?? [],
    );
  }

  // Chuyển từ TableModel sang JSON
  Map<String, dynamic> toJson() {
    return {
      'tableID': tableID,
      'name': name,
      'location': location,
      'qrCode': qrCode,
    };
  }

  TableModel copyWith({
    int? tableID,
    String? name,
    String? location,
    String? qrCode,
    String? status,
    String? createdAt,
    List<dynamic>? orders,
  }) {
    return TableModel(
      tableID: tableID ?? this.tableID,
      name: name ?? this.name,
      location: location ?? this.location,
      qrCode: qrCode ?? this.qrCode,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      orders: orders ?? this.orders,
    );
  }
}
