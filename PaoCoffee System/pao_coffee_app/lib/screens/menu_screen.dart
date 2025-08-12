import 'package:flutter/material.dart';

class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Thực đơn'),
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'Đồ uống'),
              Tab(text: 'Đồ ăn'),
              Tab(text: 'Tráng miệng'),
              Tab(text: 'Khác'),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () {
                // TODO: Thêm món mới
              },
            ),
          ],
        ),
        body: TabBarView(
          children: [
            _buildMenuList('Đồ uống'),
            _buildMenuList('Đồ ăn'),
            _buildMenuList('Tráng miệng'),
            _buildMenuList('Khác'),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuList(String category) {
    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: 10, // Số lượng món mẫu
      itemBuilder: (context, index) {
        return Card(
          margin: const EdgeInsets.only(bottom: 16.0),
          child: ListTile(
            leading: Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.restaurant, size: 30),
            ),
            title: Text('Món ${index + 1}'),
            subtitle: Text('Mô tả món ${index + 1}'),
            trailing: Text(
              '${(index + 1) * 10000}đ',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.brown,
              ),
            ),
            onTap: () {
              // TODO: Xử lý khi nhấn vào món
            },
          ),
        );
      },
    );
  }
}
