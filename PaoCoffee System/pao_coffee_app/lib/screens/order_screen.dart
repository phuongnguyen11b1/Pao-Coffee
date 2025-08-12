import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'order_detail_screen.dart';
import '../services/api_service.dart';
import '../models/order.dart';

class OrderScreen extends StatefulWidget {
  const OrderScreen({super.key});

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  late Future<List<Order>> _ordersFuture;

  @override
  void initState() {
    super.initState();
    _ordersFuture = ApiService().fetchOrders();
  }

  void _reloadOrders() {
    setState(() {
      _ordersFuture = ApiService().fetchOrders();
    });
  }

  String _formatCurrency(num amount) {
    final formatCurrency = NumberFormat.currency(locale: 'vi_VN', symbol: '₫');
    return formatCurrency.format(amount);
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Đơn hàng'),
          backgroundColor: const Color(0xFF026838),
          foregroundColor: Colors.white,
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Đang xử lý'),
              Tab(text: 'Hoàn thành'),
              Tab(text: 'Đã hủy'),
            ],
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
          ),
        ),
        body: TabBarView(
          children: [
            _buildOrderList('Đang xử lý'),
            _buildOrderList('Hoàn thành'),
            _buildOrderList('Đã hủy'),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderList(String status) {
    return FutureBuilder<List<Order>>(
      future: _ordersFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Center(child: Text('Lỗi: ${snapshot.error}'));
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('Không có đơn hàng nào.'));
        }
        int normalizePrice(num price) =>
            (price < 1000 ? price * 1000 : price).toInt();
        final filtered = snapshot.data!.where((order) {
          final orderStatus = (order.status ?? '').toLowerCase().trim();
          if (status == 'Đang xử lý') {
            // Đơn chưa hoàn thành và chưa hủy
            return !(orderStatus == 'completed' ||
                orderStatus == 'hoàn thành' ||
                orderStatus == 'complete' ||
                orderStatus == 'done' ||
                orderStatus == 'cancelled' ||
                orderStatus == 'đã hủy' ||
                orderStatus == 'canceled' ||
                orderStatus == 'hủy');
          } else if (status == 'Hoàn thành') {
            return ['completed', 'hoàn thành', 'complete', 'done']
                .contains(orderStatus);
          } else {
            return ['cancelled', 'đã hủy', 'canceled', 'hủy']
                .contains(orderStatus);
          }
        }).toList();

        if (filtered.isEmpty) {
          return const Center(child: Text('Không có đơn hàng nào.'));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16.0),
          itemCount: filtered.length,
          itemBuilder: (context, index) {
            final order = filtered[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 16.0),
              child: InkWell(
                onTap: () async {
                  final needReload = await Navigator.push<bool>(
                    context,
                    MaterialPageRoute(
                      builder: (context) => OrderDetailScreen(
                        order: order,
                        orderType: status == 'Đang xử lý'
                            ? 'processing'
                            : status == 'Hoàn thành'
                                ? 'completed'
                                : 'cancelled',
                      ),
                    ),
                  );
                  // Chỉ reload khi cần thiết (khi hoàn thành đơn hàng)
                  if (needReload == true) {
                    _reloadOrders();
                  }
                },
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Đơn hàng #${order.orderID}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            _formatCurrency(order.orderDetails.fold(
                                0,
                                (total, item) =>
                                    total +
                                    normalizePrice(item.price) *
                                        item.quantity)),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF026838),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Text(
                            'Bàn ${order.tableID} - Tầng 1',
                            style: TextStyle(
                              color: Colors.grey[600],
                            ),
                          ),
                          const SizedBox(width: 16),
                          Text(
                            order.createdAt.toString().substring(11, 16),
                            style: TextStyle(
                              color: Colors.grey[600],
                            ),
                          ),
                          const SizedBox(width: 16),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF026838).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${order.orderDetails.length} món',
                              style: const TextStyle(
                                color: Color(0xFF026838),
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: status == 'Đang xử lý'
                                  ? Colors.orange.withOpacity(0.1)
                                  : status == 'Hoàn thành'
                                      ? Colors.green.withOpacity(0.1)
                                      : Colors.red.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              status,
                              style: TextStyle(
                                color: status == 'Đang xử lý'
                                    ? Colors.orange
                                    : status == 'Hoàn thành'
                                        ? Colors.green
                                        : Colors.red,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
