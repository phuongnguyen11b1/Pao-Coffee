import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import '../services/api_service.dart';
import '../models/order.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  DateTime selectedDate = DateTime.now();
  int selectedWeek = 0;
  int selectedMonth = 0;
  DateTimeRange? selectedWeekRange;
  DateTimeRange? selectedMonthRange;

  // Dữ liệu thống kê
  double totalRevenue = 0;
  double cashRevenue = 0;
  double transferRevenue = 0;
  int totalOrders = 0;
  int dineInOrders = 0;
  int takeAwayOrders = 0;
  List<dynamic> topProducts = [];
  List<Map<String, dynamic>> weeklyData = [];
  List<Map<String, dynamic>> monthlyData = [];
  bool isLoading = true;
  bool hasError = false;
  List<Order> completedOrders = [];

  String currentPeriodText = '';

  void _handleTabSelection() {
    if (_tabController.indexIsChanging) {
      setState(() {
        _updatePeriodText();
        _fetchData();
      });
    }
  }

  void _updatePeriodText() {
    if (_tabController.index == 0) {
      currentPeriodText =
          '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}';
    } else if (_tabController.index == 1 && selectedWeekRange != null) {
      final start = selectedWeekRange!.start;
      final end = selectedWeekRange!.end;
      currentPeriodText =
          '${start.day}/${start.month} - ${end.day}/${end.month}/${end.year}';
    } else if (_tabController.index == 2 && selectedMonthRange != null) {
      final month = selectedMonthRange!.start;
      currentPeriodText = 'Tháng ${month.month}/${month.year}';
    }
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(_handleTabSelection);
    selectedWeek = ((selectedDate.day - 1) ~/ 7) + 1;
    selectedMonth = selectedDate.month;
    _updateWeekRange();
    _updateMonthRange();
    _updatePeriodText();
    _fetchData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _updateWeekRange() {
    final date = selectedDate;
    final startOfWeek = date.subtract(Duration(days: date.weekday - 1));
    final endOfWeek = startOfWeek.add(const Duration(days: 6));
    selectedWeekRange = DateTimeRange(start: startOfWeek, end: endOfWeek);
  }

  void _updateMonthRange() {
    final date = selectedDate;
    final firstDay = DateTime(date.year, date.month, 1);
    final lastDay = date.month < 12
        ? DateTime(date.year, date.month + 1, 0)
        : DateTime(date.year + 1, 1, 0);
    selectedMonthRange = DateTimeRange(start: firstDay, end: lastDay);
  }

  Future<void> _fetchData() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      hasError = false;
      totalRevenue = 0;
      cashRevenue = 0;
      transferRevenue = 0;
      totalOrders = 0;
      dineInOrders = 0;
      takeAwayOrders = 0;
      topProducts = [];
    });

    try {
      if (_tabController.index == 0) {
        await Future.wait([
          fetchStatistic(),
          fetchCompletedOrdersByType(),
        ]);
      } else if (_tabController.index == 1) {
        await fetchWeeklyStatistic();
      } else {
        await fetchMonthlyStatistic();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          hasError = true;
          isLoading = false;
        });
      }
      debugPrint('Error in _fetchData: $e');
    }
  }

  Future<void> fetchStatistic() async {
    try {
      final dateStr =
          '${selectedDate.year.toString().padLeft(4, '0')}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}';
      final url = 'http://10.0.2.2:5011/api/Statistic/daily?date=$dateStr';
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (mounted) {
          setState(() {
            totalRevenue = (data['totalRevenue'] ?? 0).toDouble();
            cashRevenue = (data['cashRevenue'] ?? 0).toDouble();
            transferRevenue = (data['transferRevenue'] ?? 0).toDouble();
            topProducts = data['topProducts'] ?? [];
            isLoading = false;
          });
          await fetchCompletedOrdersByType();
        }
      } else {
        if (mounted) {
          setState(() {
            hasError = true;
            isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          hasError = true;
          isLoading = false;
        });
      }
      debugPrint('Lỗi khi tải thống kê ngày: $e');
    }
  }

  // Helper method to fetch and aggregate daily statistics for a date range
  Future<Map<String, dynamic>> _fetchDailyStatsInRange(
      DateTime start, DateTime end) async {
    double totalRevenue = 0;
    double cashRevenue = 0;
    double transferRevenue = 0;
    Map<String, dynamic> productQuantities = {};
    int totalOrders = 0;
    int dineInOrders = 0;
    int takeAwayOrders = 0;

    // Create a list of all dates in the range
    List<DateTime> days = [];
    for (DateTime date = start;
        !date.isAfter(end);
        date = date.add(const Duration(days: 1))) {
      days.add(date);
    }

    // Fetch data for each day and aggregate
    for (final date in days) {
      final dateStr =
          '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      final url = 'http://10.0.2.2:5011/api/Statistic/daily?date=$dateStr';

      try {
        final response = await http.get(Uri.parse(url));
        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);

          // Aggregate revenue
          totalRevenue += (data['totalRevenue'] ?? 0).toDouble();
          cashRevenue += (data['cashRevenue'] ?? 0).toDouble();
          transferRevenue += (data['transferRevenue'] ?? 0).toDouble();

          // Aggregate top products
          final products = data['topProducts'] ?? [];
          for (var product in products) {
            final productId = product['id'] ?? product['Id'];
            final quantity =
                (product['quantity'] ?? product['Quantity'] ?? 0).toInt();
            if (productQuantities.containsKey(productId)) {
              productQuantities[productId] = {
                'name': product['name'] ?? product['Name'],
                'quantity': productQuantities[productId]['quantity'] + quantity,
                'price': product['price'] ?? product['Price'],
                'imageUrl': product['imageUrl'] ?? product['ImageUrl']
              };
            } else {
              productQuantities[productId] = {
                'name': product['name'] ?? product['Name'],
                'quantity': quantity,
                'price': product['price'] ?? product['Price'],
                'imageUrl': product['imageUrl'] ?? product['ImageUrl']
              };
            }
          }

          // Fetch order details for this day to count order types
          final orders = await ApiService().fetchCompletedOrders(date: dateStr);
          final dailyTotalOrders = orders.length;
          final dailyDineInOrders = orders
              .where((o) => o.orderType.toLowerCase().contains('tại quán'))
              .length;
          final dailyTakeAwayOrders = orders
              .where((o) =>
                  o.orderType.toLowerCase().contains('mang về') ||
                  o.orderType.toLowerCase().contains('take away'))
              .length;

          totalOrders += dailyTotalOrders;
          dineInOrders += dailyDineInOrders;
          takeAwayOrders += dailyTakeAwayOrders;

          debugPrint('Daily stats for $dateStr:');
          debugPrint('- Total Orders: $dailyTotalOrders');
          debugPrint('- Dine-in: $dailyDineInOrders');
          debugPrint('- Take-away: $dailyTakeAwayOrders');
        }
      } catch (e) {
        debugPrint('Error fetching data for $dateStr: $e');
      }
    }

    // Convert product quantities to list and sort by quantity
    final topProducts = productQuantities.entries
        .map((e) => {
              'id': e.key,
              'Name': e.value['name'],
              'Quantity': e.value['quantity'],
              'Price': e.value['price'],
              'ImageUrl': e.value['imageUrl']
            })
        .toList();

    topProducts
        .sort((a, b) => (b['Quantity'] as int).compareTo(a['Quantity'] as int));

    debugPrint(
        'Aggregated stats from ${start.toString()} to ${end.toString()}:');
    debugPrint('- Total Revenue: $totalRevenue');
    debugPrint('- Total Orders: $totalOrders');
    debugPrint('- Dine-in Orders: $dineInOrders');
    debugPrint('- Take-away Orders: $takeAwayOrders');
    debugPrint('- Top Products: ${topProducts.length}');

    return {
      'totalRevenue': totalRevenue,
      'cashRevenue': cashRevenue,
      'transferRevenue': transferRevenue,
      'topProducts': topProducts,
      'totalOrders': totalOrders,
      'dineInOrders': dineInOrders,
      'takeAwayOrders': takeAwayOrders
    };
  }

  Future<void> fetchWeeklyStatistic() async {
    try {
      if (selectedWeekRange == null) return;
      final start = selectedWeekRange!.start;
      final end = selectedWeekRange!.end;
      debugPrint('Fetching weekly stats from $start to $end');
      final aggregatedData =
          await ApiService().fetchWeeklyStatistic(start, end);
      if (mounted) {
        setState(() {
          totalRevenue = (aggregatedData['totalRevenue'] ?? 0).toDouble();
          cashRevenue = (aggregatedData['cashRevenue'] ?? 0).toDouble();
          transferRevenue = (aggregatedData['transferRevenue'] ?? 0).toDouble();
          topProducts = List<dynamic>.from(aggregatedData['topProducts'] ?? []);
          totalOrders = (aggregatedData['totalOrders'] ?? 0).toInt();
          dineInOrders = (aggregatedData['dineInOrders'] ?? 0).toInt();
          takeAwayOrders = (aggregatedData['takeAwayOrders'] ?? 0).toInt();
          isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Lỗi khi tải thống kê tuần: $e');
      if (mounted) {
        setState(() {
          hasError = true;
          isLoading = false;
        });
      }
    }
  }

  Future<void> fetchMonthlyStatistic() async {
    try {
      if (selectedMonthRange == null) return;
      final start = selectedMonthRange!.start;
      debugPrint('Fetching monthly stats for ${start.year}-${start.month}');
      final aggregatedData =
          await ApiService().fetchMonthlyStatistic(start.year, start.month);
      if (mounted) {
        setState(() {
          totalRevenue = (aggregatedData['totalRevenue'] ?? 0).toDouble();
          cashRevenue = (aggregatedData['cashRevenue'] ?? 0).toDouble();
          transferRevenue = (aggregatedData['transferRevenue'] ?? 0).toDouble();
          topProducts = List<dynamic>.from(aggregatedData['topProducts'] ?? []);
          totalOrders = (aggregatedData['totalOrders'] ?? 0).toInt();
          dineInOrders = (aggregatedData['dineInOrders'] ?? 0).toInt();
          takeAwayOrders = (aggregatedData['takeAwayOrders'] ?? 0).toInt();
          isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          hasError = true;
          isLoading = false;
        });
      }
      debugPrint('Lỗi khi tải thống kê tháng: $e');
    }
  }

  Future<void> fetchCompletedOrdersByType() async {
    try {
      final dateStr =
          "${selectedDate.year.toString().padLeft(4, '0')}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}";
      final orders = await ApiService().fetchCompletedOrders(date: dateStr);
      setState(() {
        completedOrders = orders;
        dineInOrders = orders
            .where((o) => o.orderType.toLowerCase().contains('tại quán'))
            .length;
        takeAwayOrders = orders
            .where((o) =>
                o.orderType.toLowerCase().contains('mang về') ||
                o.orderType.toLowerCase().contains('take away'))
            .length;
        totalOrders = orders.length;
      });
    } catch (e) {
      // Có thể log lỗi nếu cần
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime now = DateTime.now();
    final DateTime lastAllowedDate = DateTime(now.year, now.month, now.day);

    if (_tabController.index == 0) {
      // Select day
      final DateTime? picked = await showDatePicker(
        context: context,
        initialDate: selectedDate.isAfter(lastAllowedDate)
            ? lastAllowedDate
            : selectedDate,
        firstDate: DateTime(2000),
        lastDate: lastAllowedDate,
        selectableDayPredicate: (DateTime date) {
          return date.isBefore(now) || date.isAtSameMomentAs(lastAllowedDate);
        },
      );

      if (picked != null && picked != selectedDate) {
        setState(() {
          selectedDate = picked;
          _updateWeekRange();
          _updateMonthRange();
          _updatePeriodText();
        });
        _fetchData();
      }
    } else if (_tabController.index == 1) {
      // Select week
      final DateTime? picked = await showDatePicker(
        context: context,
        initialDate: selectedDate.isAfter(lastAllowedDate)
            ? lastAllowedDate
            : selectedDate,
        firstDate: DateTime(2000),
        lastDate: lastAllowedDate,
        selectableDayPredicate: (DateTime date) {
          return date.isBefore(now) || date.isAtSameMomentAs(lastAllowedDate);
        },
      );

      if (picked != null) {
        setState(() {
          selectedDate = picked;
          _updateWeekRange();
          _updatePeriodText();
        });
        _fetchData();
      }
    } else {
      // Select month
      final DateTime? picked = await showDatePicker(
        context: context,
        initialDate: selectedDate.isAfter(lastAllowedDate)
            ? lastAllowedDate
            : selectedDate,
        firstDate: DateTime(2000),
        lastDate: lastAllowedDate,
        selectableDayPredicate: (DateTime date) {
          return date.isBefore(now) || date.isAtSameMomentAs(lastAllowedDate);
        },
        initialDatePickerMode: DatePickerMode.year,
      );

      if (picked != null) {
        setState(() {
          selectedDate = DateTime(picked.year, picked.month, 1);
          _updateMonthRange();
          _updatePeriodText();
        });
        _fetchData();
      }
    }
  }

  String _formatCurrency(num amount) {
    final formatter =
        NumberFormat.currency(locale: 'vi_VN', symbol: '₫', decimalDigits: 0);
    // Multiply by 1000 to convert from thousands of VND to VND
    return formatter.format(amount * 1000);
  }

  Widget _buildTabContent() {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (hasError) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Lỗi khi tải dữ liệu thống kê!'),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _fetchData,
              child: const Text('Thử lại'),
            ),
          ],
        ),
      );
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _updatePeriodText();
    });
    double total = cashRevenue + transferRevenue;
    double cashPercent = total > 0 ? (cashRevenue / total) * 100 : 0;
    double transferPercent = total > 0 ? (transferRevenue / total) * 100 : 0;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      transitionBuilder: (Widget child, Animation<double> animation) {
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.1, 0.0),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        );
      },
      child: Column(
        key: ValueKey<int>(_tabController.index),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Tổng doanh thu
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Tổng doanh thu',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _formatCurrency(cashRevenue + transferRevenue),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF026838),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 200,
                    child: PieChart(
                      PieChartData(
                        sections: [
                          PieChartSectionData(
                            value: transferRevenue,
                            title: '${transferPercent.toStringAsFixed(0)}%',
                            color: const Color(0xFF026838),
                            radius: 100,
                            titleStyle: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          PieChartSectionData(
                            value: cashRevenue,
                            title: '${cashPercent.toStringAsFixed(0)}%',
                            color: Colors.orange,
                            radius: 100,
                            titleStyle: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildLegendItem('Chuyển khoản', const Color(0xFF026838)),
                      _buildLegendItem('Tiền mặt', Colors.orange),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildRevenueItem(transferRevenue, 'Chuyển khoản'),
                      _buildRevenueItem(cashRevenue, 'Tiền mặt'),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Số lượng đơn hàng
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Số lượng đơn hàng',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildOrderItem('$dineInOrders', 'Tại quán'),
                      _buildOrderItem('$takeAwayOrders', 'Take away'),
                      _buildOrderItem('$totalOrders', 'Tổng'),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Top 5 sản phẩm
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Top 5 sản phẩm bán chạy',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ...topProducts.map((item) => _buildTopProduct(item)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Thống kê'),
        backgroundColor: const Color(0xFF026838),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.date_range),
            onPressed: () => _selectDate(context),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(80),
          child: Column(
            children: [
              TabBar(
                controller: _tabController,
                indicatorColor: Colors.white,
                indicatorWeight: 3,
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white.withOpacity(0.7),
                tabs: const [
                  Tab(text: 'Ngày'),
                  Tab(text: 'Tuần'),
                  Tab(text: 'Tháng'),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                width: double.infinity,
                color: Colors.white,
                child: Center(
                  child: Text(
                    currentPeriodText,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF026838),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: _buildTabContent(),
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Text(label),
      ],
    );
  }

  Widget _buildRevenueItem(num value, String label) {
    return Column(
      children: [
        Text(
          _formatCurrency(value),
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFF026838),
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  Widget _buildOrderItem(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Color(0xFF026838),
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  String resolveImageUrl(String url) {
    if (url.isEmpty) return '';

    try {
      final uri = Uri.tryParse(url);
      if (uri == null) return url;

      // Xử lý localhost và ImageProxy
      if (uri.host.contains('localhost') &&
          uri.path.contains('ImageProxy') &&
          uri.queryParameters.containsKey('url')) {
        return Uri.decodeFull(uri.queryParameters['url']!);
      }

      // Thêm tiền tố http nếu cần
      if (!url.startsWith('http')) {
        const baseUrl = 'http://10.0.2.2:5011';
        return url.startsWith('/') ? '$baseUrl$url' : '$baseUrl/$url';
      }

      return url;
    } catch (e) {
      debugPrint('Lỗi xử lý URL ảnh: $e');
      return url;
    }
  }

  Widget _buildErrorImage() {
    return Container(
      color: Colors.grey[300],
      child: const Center(
        child: Icon(
          Icons.error_outline,
          color: Colors.grey,
          size: 30,
        ),
      ),
    );
  }

  Widget _buildProductImage(String imageUrl) {
    if (imageUrl.isEmpty) {
      return const Center(
        child: Icon(
          Icons.fastfood,
          color: Colors.grey,
          size: 30,
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: imageUrl.startsWith('http')
          ? Image.network(
              imageUrl,
              width: 60,
              height: 60,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => _buildErrorImage(),
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return Center(
                  child: CircularProgressIndicator(
                    value: loadingProgress.expectedTotalBytes != null
                        ? loadingProgress.cumulativeBytesLoaded /
                            loadingProgress.expectedTotalBytes!
                        : null,
                    strokeWidth: 2,
                    valueColor:
                        const AlwaysStoppedAnimation<Color>(Color(0xFF026838)),
                  ),
                );
              },
            )
          : Image.asset(
              'assets/images/placeholder.png',
              width: 60,
              height: 60,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => _buildErrorImage(),
            ),
    );
  }

  Widget _buildTopProduct(dynamic item) {
    final String name = item['Name'] ?? item['name'] ?? 'Không tên';
    final int quantity = item['Quantity'] ?? item['quantity'] ?? 0;
    final dynamic imageData = item['ImageUrl'] ?? item['imageUrl'];
    final num? price = item['Price'] ?? item['price'];

    // Xử lý URL ảnh
    String? imageUrl;
    if (imageData != null) {
      if (imageData is String) {
        imageUrl = imageData;
      } else if (imageData is Map) {
        imageUrl = imageData['url'] ?? imageData['Url'];
      }
    }

    final resolvedImageUrl =
        imageUrl?.isNotEmpty == true ? resolveImageUrl(imageUrl!) : '';

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      child: InkWell(
        borderRadius: BorderRadius.circular(8.0),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            children: [
              // Hình ảnh sản phẩm
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.grey[200],
                ),
                child: _buildProductImage(resolvedImageUrl),
              ),

              const SizedBox(width: 16),

              // Thông tin sản phẩm
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (price != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 4.0),
                        child: Text(
                          _formatCurrency(price),
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              // Số lượng
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF026838).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$quantity',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF026838),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
