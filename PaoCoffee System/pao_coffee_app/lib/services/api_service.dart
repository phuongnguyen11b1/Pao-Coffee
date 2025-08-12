import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/product.dart';
import '../models/table.dart';
import '../models/category.dart';
import 'package:image_picker/image_picker.dart';
import '../models/order.dart';
import '../models/user.dart';

class ApiService {
  static const String baseUrl = 'http://10.0.2.2:5011/api';

  // Helper method to calculate total price from order items
  double _calculateTotal(List<OrderDetail> orderDetails) {
    return orderDetails.fold(
        0.0, (double sum, item) => sum + (item.price * item.quantity));
  }

  // Helper method to handle API errors
  void _handleError(String operation, dynamic error) {
    print('Lỗi trong $operation: $error');
    if (error is http.Response) {
      print('Mã lỗi: ${error.statusCode}');
      print('Chi tiết lỗi: ${error.body}');
    }
  }

  // Cập nhật trạng thái thanh toán (PaymentStatus) theo orderId
  Future<bool> updatePaymentStatus(int orderId, String newStatus) async {
    try {
      final statusToSend = newStatus.trim().toLowerCase();
      print(
          'Đang cập nhật trạng thái thanh toán cho đơn hàng $orderId thành: $statusToSend');

      // Lấy thông tin payment hiện tại
      final paymentUrl = '$baseUrl/Payment/order/$orderId';
      final paymentResponse = await http.get(Uri.parse(paymentUrl));

      if (paymentResponse.statusCode == 200) {
        // Payment tồn tại, cập nhật
        final paymentData = jsonDecode(paymentResponse.body);
        final payment = paymentData is List ? paymentData.first : paymentData;
        final paymentId = payment['paymentID'];

        final updateUrl = '$baseUrl/Payment/$paymentId';
        final updateData = {
          'paymentID': paymentId,
          'orderID': orderId,
          'amount': payment['amount'] ?? 0,
          'paymentMethod': payment['paymentMethod'] ?? 'Cash',
          'paymentStatus': statusToSend,
          'qrCode': payment['qrCode'],
          'bankAccount': payment['bankAccount'],
          'bankName': payment['bankName'],
          'createdAt': payment['createdAt'] ?? DateTime.now().toIso8601String(),
        };

        print('Gửi dữ liệu cập nhật payment: $updateData');

        final updateResponse = await http.put(
          Uri.parse(updateUrl),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(updateData),
        );

        if (updateResponse.statusCode == 200) {
          print('Cập nhật trạng thái thanh toán thành công: $statusToSend');
          print('Response: ${updateResponse.body}');
          return true;
        } else {
          print(
              'Lỗi khi cập nhật payment. Mã lỗi: ${updateResponse.statusCode}');
          print('Chi tiết lỗi: ${updateResponse.body}');
          return false;
        }
      } else if (paymentResponse.statusCode == 404) {
        // Payment chưa tồn tại, tạo mới
        print('Chưa có payment, đang tạo mới...');
        final order = await getOrderById(orderId);
        final total = _calculateTotal(order.orderDetails);

        final createUrl = '$baseUrl/Payment';
        final createData = {
          'orderID': orderId,
          'amount': total,
          'paymentMethod': 'Cash',
          'paymentStatus': statusToSend,
          'createdAt': DateTime.now().toIso8601String(),
        };

        print('Gửi dữ liệu tạo payment mới: $createData');

        final createResponse = await http.post(
          Uri.parse(createUrl),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(createData),
        );

        if (createResponse.statusCode == 200 ||
            createResponse.statusCode == 201) {
          print('Tạo payment mới thành công với trạng thái: $statusToSend');
          print('Response: ${createResponse.body}');
          return true;
        } else {
          print(
              'Lỗi khi tạo payment mới. Mã lỗi: ${createResponse.statusCode}');
          print('Chi tiết lỗi: ${createResponse.body}');
          return false;
        }
      } else {
        print(
            'Lỗi khi lấy thông tin payment. Mã lỗi: ${paymentResponse.statusCode}');
        print('Chi tiết lỗi: ${paymentResponse.body}');
        return false;
      }
    } catch (e, stackTrace) {
      print('Lỗi trong updatePaymentStatus: $e');
      print('Stack trace: $stackTrace');
      return false;
    }
  }

  // Lấy thông tin đơn hàng theo ID
  Future<Order> getOrderById(int orderId) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/Order/$orderId'));
      if (response.statusCode == 200) {
        return Order.fromJson(jsonDecode(response.body));
      } else {
        _handleError('getOrderById', response);
        throw Exception('Không lấy được thông tin đơn hàng');
      }
    } catch (e) {
      _handleError('getOrderById', e);
      rethrow;
    }
  }

  // Cập nhật trạng thái đơn hàng và các trường thời gian tương ứng
  Future<bool> updateOrderStatus(int orderId, String status,
      {String? timeField}) async {
    try {
      final url = '$baseUrl/Order/update-status';
      final body = <String, Object>{
        'orderID': orderId,
        'status': status,
      };

      if (timeField != null) {
        body['timeField'] = timeField;
      }

      print('Đang cập nhật trạng thái đơn hàng $orderId thành: $status');
      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        print('Cập nhật trạng thái đơn hàng thành công');
        return true;
      } else {
        _handleError('updateOrderStatus', response);
        return false;
      }
    } catch (e) {
      _handleError('updateOrderStatus', e);
      return false;
    }
  }

  // Lấy danh sách đơn hàng
  Future<List<Order>> fetchOrders() async {
    final response =
        await http.get(Uri.parse('http://10.0.2.2:5011/api/Order'));
    if (response.statusCode == 200) {
      List<dynamic> body = jsonDecode(response.body);
      return body.map((item) => Order.fromJson(item)).toList();
    } else {
      throw Exception('Failed to load orders');
    }
  }

  // Lấy danh sách đơn hàng đã hoàn thành
  Future<List<Order>> fetchCompletedOrders({String? date}) async {
    final response =
        await http.get(Uri.parse('http://10.0.2.2:5011/api/Order'));
    if (response.statusCode == 200) {
      List<dynamic> body = jsonDecode(response.body);
      final allCompleted = body
          .map((item) => Order.fromJson(item))
          .where((order) => (order.status.toLowerCase() == 'completed' ||
              order.status.toLowerCase() == 'hoàn thành'))
          .toList();
      if (date != null && date.isNotEmpty) {
        // Lọc theo ngày tạo đơn (CreatedAt)
        return allCompleted.where((order) {
          final created = order.createdAt;
          final ymd =
              '${created.year.toString().padLeft(4, '0')}-${created.month.toString().padLeft(2, '0')}-${created.day.toString().padLeft(2, '0')}';
          return ymd == date;
        }).toList();
      }
      return allCompleted;
    } else {
      throw Exception('Failed to load completed orders');
    }
  }

  Future<List<Product>> fetchProducts() async {
    final response =
        await http.get(Uri.parse('http://10.0.2.2:5011/api/Product'));
    if (response.statusCode == 200) {
      List<dynamic> body = jsonDecode(response.body);
      List<Product> products =
          body.map((item) => Product.fromJson(item)).toList();
      return products;
    } else {
      throw Exception('Failed to load products');
    }
  }

  // Lấy danh sách bàn
  Future<List<TableModel>> fetchTables() async {
    final response =
        await http.get(Uri.parse('http://10.0.2.2:5011/api/Table'));
    if (response.statusCode == 200) {
      List<dynamic> body = jsonDecode(response.body);
      List<TableModel> tables =
          body.map((item) => TableModel.fromJson(item)).toList();
      return tables;
    } else {
      throw Exception('Failed to load tables');
    }
  }

  // Tạo bàn mới
  Future<TableModel> createTable(TableModel table) async {
    final response = await http.post(
      Uri.parse('http://10.0.2.2:5011/api/Table'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(table.toJson()),
    );
    if (response.statusCode == 201 || response.statusCode == 200) {
      return TableModel.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to create table');
    }
  }

  // (Tuỳ chọn) Sửa bàn
  Future<TableModel> updateTable(TableModel table) async {
    final response = await http.put(
      Uri.parse('http://10.0.2.2:5011/api/Table/${table.tableID}'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(table.toJson()),
    );
    if (response.statusCode == 200) {
      if (response.body.isNotEmpty) {
        return TableModel.fromJson(jsonDecode(response.body));
      } else {
        // Nếu backend trả về body rỗng, trả về object cũ (đã cập nhật thành công)
        return table;
      }
    } else if (response.statusCode == 204) {
      // No Content, coi như thành công
      return table;
    } else {
      throw Exception('Failed to update table: ${response.body}');
    }
  }

  // Xóa bàn
  Future<void> deleteTable(int tableId) async {
    final response = await http.delete(
      Uri.parse('http://10.0.2.2:5011/api/Table/$tableId'),
    );
    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Failed to delete table');
    }
  }

  // =============== CATEGORY (Danh mục) ===============
  Future<List<CategoryModel>> fetchCategories() async {
    final response =
        await http.get(Uri.parse('http://10.0.2.2:5011/api/Category'));
    if (response.statusCode == 200) {
      List<dynamic> body = jsonDecode(response.body);
      return body.map((item) => CategoryModel.fromJson(item)).toList();
    } else {
      throw Exception('Failed to load categories');
    }
  }

  Future<CategoryModel> createCategory(CategoryModel category) async {
    final response = await http.post(
      Uri.parse('http://10.0.2.2:5011/api/Category'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(category.toJson()),
    );
    if (response.statusCode == 201 || response.statusCode == 200) {
      return CategoryModel.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to create category');
    }
  }

  Future<CategoryModel> updateCategory(CategoryModel category) async {
    final response = await http.put(
      Uri.parse('http://10.0.2.2:5011/api/Category/${category.categoryID}'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(category.toJson()),
    );
    if (response.statusCode == 200) {
      return CategoryModel.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to update category');
    }
  }

  Future<void> deleteCategory(int categoryID) async {
    final response = await http.delete(
      Uri.parse('http://10.0.2.2:5011/api/Category/$categoryID'),
    );
    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Failed to delete category');
    }
  }

  // Hàm upload ảnh trả về url ảnh trên server
  Future<String?> uploadImage(XFile image) async {
    var request = http.MultipartRequest(
        'POST', Uri.parse('http://10.0.2.2:5011/api/Upload'));
    request.files.add(await http.MultipartFile.fromPath('file', image.path));
    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['url'] as String?;
    } else {
      throw Exception('Upload ảnh thất bại');
    }
  }

  // Hàm thêm món mới
  Future<void> addProduct({
    required String name,
    required double price,
    String? imageUrl,
    required int categoryID,
  }) async {
    final response = await http.post(
      Uri.parse('http://10.0.2.2:5011/api/Product'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name,
        'price': price,
        'imageURL': imageUrl,
        'categoryID': categoryID,
        'bestSeller': false,
      }),
    );
    if (response.statusCode != 201 &&
        response.statusCode != 200 &&
        response.statusCode != 204) {
      print('Lỗi backend: ${response.body}');
      throw Exception('Thêm món thất bại');
    }
  }

  // Thêm user mới
  Future<void> addUser({
    required String phone,
    required String password,
    required String fullName,
    required String role,
    DateTime? birthDate,
    String? gender,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/User'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'phone': phone,
        'password': password,
        'fullName': fullName,
        'role': role,
        'birthDate': birthDate?.toIso8601String(),
        'gender': gender,
      }),
    );
    if (response.statusCode != 201 && response.statusCode != 200) {
      print('Lỗi backend: ${response.body}');
      throw Exception('Thêm nhân viên thất bại');
    }
  }

  Future<Map<String, dynamic>> fetchStatisticRange(
      DateTime start, DateTime end) async {
    double totalRevenue = 0;
    double cashRevenue = 0;
    double transferRevenue = 0;
    int totalOrders = 0;
    Map<String, dynamic> productQuantities = {};

    for (DateTime date = start;
        !date.isAfter(end);
        date = date.add(const Duration(days: 1))) {
      final dateStr =
          '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      final url = '$baseUrl/Statistic/daily?date=$dateStr';
      try {
        final response = await http.get(Uri.parse(url));
        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          totalRevenue += (data['totalRevenue'] ?? 0).toDouble();
          cashRevenue += (data['cashRevenue'] ?? 0).toDouble();
          transferRevenue += (data['transferRevenue'] ?? 0).toDouble();
          totalOrders += ((data['totalOrders'] ?? 0) as num).toInt();
          final products = data['topProducts'] ?? data['TopProducts'] ?? [];
          for (var product in products) {
            final name = product['Name'] ?? product['name'];
            final quantityRaw = product['Quantity'] ?? product['quantity'] ?? 0;
            final quantity = (quantityRaw is int)
                ? quantityRaw
                : (quantityRaw is double)
                    ? quantityRaw.toInt()
                    : int.tryParse(quantityRaw.toString()) ?? 0;
            if (productQuantities.containsKey(name)) {
              productQuantities[name]['quantity'] =
                  (((productQuantities[name]['quantity'] as num).toInt()) +
                          quantity)
                      .toInt();
            } else {
              productQuantities[name] = {
                'name': name,
                'quantity': quantity,
              };
            }
          }
        }
      } catch (e) {}
    }
    // Lấy top 5 sản phẩm bán chạy
    final topProducts = productQuantities.values.toList();
    topProducts
        .sort((a, b) => (b['quantity'] as int).compareTo(a['quantity'] as int));
    final top5 = topProducts.take(5).toList();
    return {
      'totalRevenue': totalRevenue,
      'cashRevenue': cashRevenue,
      'transferRevenue': transferRevenue,
      'totalOrders': totalOrders,
      'topProducts': top5,
    };
  }

  // Lấy thống kê theo tuần
  Future<Map<String, dynamic>> fetchWeeklyStatistic(
      DateTime startDate, DateTime endDate) async {
    try {
      final url =
          '$baseUrl/Statistic/weekly?startDate=${startDate.toIso8601String()}&endDate=${endDate.toIso8601String()}';
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to load weekly statistics');
      }
    } catch (e) {
      rethrow;
    }
  }

  // Lấy thống kê theo tháng
  Future<Map<String, dynamic>> fetchMonthlyStatistic(
      int year, int month) async {
    try {
      final url = '$baseUrl/Statistic/monthly?year=$year&month=$month';
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to load monthly statistics');
      }
    } catch (e) {
      rethrow;
    }
  }

  // Đăng nhập
  Future<UserModel?> login(String phone, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/User/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'phone': phone, 'password': password}),
    );
    if (response.statusCode == 200) {
      return UserModel.fromJson(jsonDecode(response.body));
    }
    return null;
  }

  // Cập nhật thông tin user
  Future<void> updateUser(UserModel user) async {
    final response = await http.put(
      Uri.parse('$baseUrl/User/${user.userID}'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(user.toJson()),
    );
    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Cập nhật thông tin thất bại');
    }
  }

  // Xóa user
  Future<void> deleteUser(int userID) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/User/$userID'),
    );
    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Xóa tài khoản thất bại');
    }
  }

  // Đổi mật khẩu
  Future<bool> changePassword(
      {required int userID,
      required String oldPassword,
      required String newPassword}) async {
    final response = await http.post(
      Uri.parse('$baseUrl/User/change-password'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'userID': userID,
        'oldPassword': oldPassword,
        'newPassword': newPassword,
      }),
    );
    if (response.statusCode == 200) {
      return true;
    }
    return false;
  }

  // Cập nhật trạng thái hoạt động của user
  Future<void> updateUserActiveStatus(int userID, bool isActive) async {
    final response = await http.put(
      Uri.parse('$baseUrl/User/$userID/active'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(isActive),
    );
    if (response.statusCode != 200) {
      throw Exception('Cập nhật trạng thái hoạt động thất bại');
    }
  }
}
