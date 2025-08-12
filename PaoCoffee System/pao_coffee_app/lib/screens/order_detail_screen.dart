import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/order.dart';
import '../services/api_service.dart';

// Make sure to run 'flutter pub get' if you get any import errors
// Also ensure the path to the files is correct in your pubspec.yaml

class OrderDetailScreen extends StatefulWidget {
  final Order order;
  final String orderType;

  const OrderDetailScreen({
    super.key,
    required this.order,
    this.orderType = 'processing',
  });

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  late Order _latestOrder;
  bool _isProcessing = false;
  late final ApiService _apiService;
  late String _currentStatus;
  bool _hasCompletedLastStep = false;
  bool _mounted = true;
  final List<Map<String, dynamic>> _statuses = [
    {
      'title': 'Khách hàng đặt đơn',
      'icon': Icons.shopping_cart,
      'timeKey': 'createdAt',
    },
    {
      'title': 'Nhân viên xác nhận đơn',
      'icon': Icons.check_circle,
      'timeKey': 'confirmedAt',
    },
    {
      'title': 'Nhân viên pha chế món',
      'icon': Icons.coffee,
      'timeKey': 'processedAt',
    },
    {
      'title': 'Nhân viên phục vụ đơn',
      'icon': Icons.room_service,
      'timeKey': 'servedAt',
    },
    {
      'title': 'Khách hàng thanh toán',
      'icon': Icons.payment,
      'timeKey': 'paidAt',
    },
  ];

  String mapDbStatusToUi(String dbStatus) {
    switch (dbStatus.toLowerCase()) {
      case 'pending':
        return 'Khách hàng đặt đơn';
      case 'nhân viên xác nhận đơn':
        return 'Nhân viên xác nhận đơn';
      case 'nhân viên pha chế món':
        return 'Nhân viên pha chế món';
      case 'nhân viên phục vụ đơn':
        return 'Nhân viên phục vụ đơn';
      case 'khách hàng thanh toán':
        return 'Khách hàng thanh toán';
      case 'completed':
        return 'Khách hàng thanh toán';
      case 'cancelled':
        return 'Khách hàng đặt đơn';
      default:
        return dbStatus;
    }
  }

  @override
  void initState() {
    super.initState();
    _apiService = ApiService();
    _latestOrder = widget.order;
    _currentStatus = mapDbStatusToUi(widget.order.status);
    if (_currentStatus == 'Khách hàng đặt đơn') {
      _currentStatus = 'Nhân viên xác nhận đơn';
    }
    _hasCompletedLastStep = _currentStatus == _statuses.last['title'];
  }

  @override
  void dispose() {
    _mounted = false;
    super.dispose();
  }

  void _safeSetState(VoidCallback fn) {
    if (_mounted) {
      setState(fn);
    }
  }

  Future<void> _updateOrderStatus(String newStatus) async {
    if (!_mounted) return;

    // Xác định timeField phù hợp với từng trạng thái
    String? timeField;
    switch (newStatus.toLowerCase()) {
      case 'nhân viên xác nhận đơn':
        timeField = 'confirmedAt';
        break;
      case 'nhân viên pha chế món':
        timeField = 'processedAt';
        break;
      case 'nhân viên phục vụ đơn':
        timeField = 'servedAt';
        break;
      case 'khách hàng thanh toán':
        timeField = 'paidAt';
        break;
      case 'completed':
        timeField = 'completedAt';
        break;
      case 'cancelled':
        timeField = 'cancelledAt';
        break;
      default:
        timeField = null;
    }

    try {
      _safeSetState(() => _isProcessing = true);

      // Update order status
      final success = await _apiService.updateOrderStatus(
        _latestOrder.orderID,
        newStatus,
        timeField: timeField,
      );

      if (!_mounted) return;

      if (success) {
        // Update local state
        _safeSetState(() {
          _latestOrder = _latestOrder.copyWith(status: newStatus);
          _currentStatus = mapDbStatusToUi(newStatus);
        });

        // Nếu trạng thái là Completed thì cập nhật PaymentStatus
        if (newStatus.toLowerCase() == 'completed') {
          final paymentSuccess = await _apiService.updatePaymentStatus(
              _latestOrder.orderID, 'completed');

          if (!_mounted) return;

          if (paymentSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Cập nhật trạng thái thanh toán thành công'),
                backgroundColor: Colors.green,
              ),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Cập nhật trạng thái thanh toán thất bại'),
                backgroundColor: Colors.red,
              ),
            );
          }
        }

        // Hiển thị thông báo thành công
        if (_mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Cập nhật trạng thái đơn hàng thành công'),
              backgroundColor: Colors.green,
            ),
          );
        }

        // Nếu là hoàn thành đơn hàng, quay về màn hình danh sách
        if (newStatus.toLowerCase() == 'completed' && _mounted) {
          Navigator.pop(context, true); // Trả về true để báo hiệu cần reload
        }
      } else {
        if (_mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Có lỗi xảy ra khi cập nhật đơn hàng'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (_mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Lỗi kết nối'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (_mounted) {
        _safeSetState(() => _isProcessing = false);
      }
    }
  }

  Future<void> _cancelOrder() async {
    if (!_mounted) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận hủy đơn hàng'),
        content: const Text('Bạn có chắc chắn muốn hủy đơn hàng này?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Xác nhận', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true && _mounted) {
      await _updateOrderStatus('Cancelled');
    }
  }

  Future<void> _completeOrder() async {
    if (!_mounted) return;
    await _updateOrderStatus('Completed');
  }

  int normalizePrice(num price) =>
      (price < 1000 ? price * 1000 : price).toInt();

  int _getStatusIndex(String status) {
    return _statuses.indexWhere((s) => s['title'] == status);
  }

  Widget _buildOrderItem(String image, String name, int quantity, int price) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: image.startsWith('http')
                ? Image.network(
                    image,
                    width: 60,
                    height: 60,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: 60,
                        height: 60,
                        color: Colors.grey[300],
                        child: const Icon(Icons.fastfood),
                      );
                    },
                  )
                : Image.asset(
                    image.isNotEmpty ? image : 'assets/images/placeholder.png',
                    width: 60,
                    height: 60,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: 60,
                        height: 60,
                        color: Colors.grey[300],
                        child: const Icon(Icons.fastfood),
                      );
                    },
                  ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '$quantity x ${_formatCurrency(price)}',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          Text(
            _formatCurrency(quantity * price),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF026838),
            ),
          ),
        ],
      ),
    );
  }

  String resolveImageUrl(String url) {
    final uri = Uri.tryParse(url);
    if (uri != null &&
        uri.host.contains('localhost') &&
        uri.path.contains('ImageProxy') &&
        uri.queryParameters.containsKey('url')) {
      return Uri.decodeFull(uri.queryParameters['url']!);
    }
    return url;
  }

  String _formatCurrency(num amount) {
    final formatter = NumberFormat.currency(locale: 'vi_VN', symbol: '₫');
    return formatter.format(amount);
  }

  String _formatTime(DateTime? dt) {
    if (dt == null) return '';
    return '${dt.hour}:${dt.minute.toString().padLeft(2, '0')} ${dt.day}/${dt.month}/${dt.year}';
  }

  String _getTitle() {
    if (_latestOrder.status.toLowerCase() == 'completed') {
      return 'Chi tiết đơn hàng đã hoàn thành';
    } else if (_latestOrder.status.toLowerCase() == 'cancelled') {
      return 'Đơn hàng đã hủy';
    } else {
      return 'Chi tiết đơn hàng';
    }
  }

  @override
  Widget build(BuildContext context) {
    final order = _latestOrder;
    int total = order.orderDetails
        .fold<int>(0, (sum, d) => sum + normalizePrice(d.price) * d.quantity);

    return Scaffold(
      appBar: AppBar(
        title: Text(_getTitle()),
        backgroundColor: const Color(0xFF026838),
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 24),
            // Timeline trạng thái
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _statuses.length,
              itemBuilder: (context, index) {
                final isCancelled = (widget.orderType == 'cancelled' ||
                    _latestOrder.status.toLowerCase().contains('cancel'));
                final status = _statuses[index];
                final String statusTitle = (isCancelled && index == 1)
                    ? 'Đơn đã bị hủy'
                    : status['title'];
                final isCompleted =
                    index == 0 || _getStatusIndex(_currentStatus) >= index;
                final isCurrent = _getStatusIndex(_currentStatus) == index;
                // Lấy thời gian động từ order
                final Map<String, DateTime?> statusTimes = {
                  'createdAt': widget.order.createdAt,
                  'confirmedAt': widget.order.confirmedAt,
                  'processedAt': widget.order.processedAt,
                  'servedAt': widget.order.servedAt,
                  'paidAt': widget.order.paidAt,
                };
                final key = status['timeKey'] as String?;
                final dt = statusTimes[key];

                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Icon và line
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: isCompleted
                                  ? const Color(0xFF026838)
                                  : Colors.grey[300],
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              status['icon'],
                              color: isCompleted ? Colors.white : Colors.grey,
                              size: 20,
                            ),
                          ),
                          if (index < _statuses.length - 1)
                            Container(
                              width: 2,
                              height: 40,
                              color: isCompleted
                                  ? const Color(0xFF026838)
                                  : Colors.grey[300],
                            ),
                        ],
                      ),
                      const SizedBox(width: 16),
                      // Nội dung
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  statusTitle,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: isCompleted
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                    color: isCompleted
                                        ? const Color(0xFF026838)
                                        : Colors.grey,
                                  ),
                                ),
                                // Show button for current status, but not for cancelled/completed orders
                                if (isCurrent &&
                                    widget.orderType == 'processing' &&
                                    index > 0 &&
                                    index < _statuses.length)
                                  ElevatedButton(
                                    onPressed: _isProcessing
                                        ? null
                                        : () async {
                                            setState(() {
                                              _isProcessing = true;
                                            });
                                            String statusToSend =
                                                _statuses[index]['title'];
                                            await _updateOrderStatus(
                                                statusToSend);
                                            String nextStatus;
                                            if (index < _statuses.length - 1) {
                                              nextStatus =
                                                  _statuses[index + 1]['title'];
                                            } else {
                                              nextStatus =
                                                  _statuses.last['title'];
                                            }
                                            final apiService = ApiService();
                                            final updatedOrder =
                                                await apiService.getOrderById(
                                                    _latestOrder.orderID);
                                            if (mounted) {
                                              setState(() {
                                                _latestOrder = updatedOrder;
                                                _currentStatus = nextStatus;
                                                _isProcessing = false;
                                              });
                                            } else {
                                              _isProcessing = false;
                                            }
                                          },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF026838),
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 12, vertical: 6),
                                      textStyle: const TextStyle(fontSize: 13),
                                    ),
                                    child: const Text('Tiếp nhận'),
                                  ),
                              ],
                            ),
                            if (dt != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 2.0),
                                child: Text(
                                  _formatTime(dt),
                                  style: TextStyle(
                                    color: isCompleted
                                        ? const Color(0xFF026838)
                                        : Colors.grey,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text(
                        'Mã đơn hàng: ',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      Text(
                        '#${order.orderID}',
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Thông tin khách hàng',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    order.customerName.isNotEmpty
                        ? order.customerName
                        : 'Không có',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    order.customerPhone.isNotEmpty
                        ? order.customerPhone
                        : 'Không có',
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Ghi chú: ',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      Expanded(
                        child: Text(
                          order.notes.isNotEmpty ? order.notes : 'Không có',
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Danh sách món
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Chi tiết đơn hàng',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Hiển thị danh sách món
                  ...order.orderDetails.map<Widget>((item) {
                    final imageUrl = resolveImageUrl(item.productImageUrl);
                    return _buildOrderItem(
                      imageUrl.isNotEmpty
                          ? imageUrl
                          : 'assets/images/placeholder.png',
                      item.productName,
                      item.quantity,
                      normalizePrice(item.price),
                    );
                  }),
                ],
              ),
            ),
            // Tổng cộng
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Tổng cộng',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    _formatCurrency(total),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                ],
              ),
            ),
            if (widget.orderType == 'processing')
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _cancelOrder,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: Colors.black,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              side: const BorderSide(
                                color: Color(0xFF026838),
                                width: 0.7,
                              ),
                            ),
                            child: const Text('Hủy đơn hàng'),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _completeOrder,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF026838),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            child: const Text('Hoàn thành đơn hàng'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
