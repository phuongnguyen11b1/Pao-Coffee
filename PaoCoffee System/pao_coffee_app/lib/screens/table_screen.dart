import 'package:flutter/material.dart';
import 'table_detail_screen.dart';
import 'add_table_screen.dart'; // thêm import AddTableScreen
import '../services/api_service.dart';
import '../models/table.dart';

class TableScreen extends StatefulWidget {
  const TableScreen({super.key});

  @override
  State<TableScreen> createState() => _TableScreenState();
}

class _TableScreenState extends State<TableScreen> {
  final ApiService _apiService = ApiService();
  List<TableModel> _tables = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchTables();
  }

  Future<void> _fetchTables() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final tables = await _apiService.fetchTables();
      setState(() {
        _tables = tables;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  void _onAddTable() async {
    final createdTable = await Navigator.push<TableModel>(
      context,
      MaterialPageRoute(
        builder: (context) => AddTableScreen(
          tableNumber: '',
          floor: 0,
        ),
      ),
    );
    if (createdTable != null) {
      await _fetchTables();
    }
  }

  void _onTableTap(TableModel table) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TableDetailScreen(
          tableModel: table,
          isNewTable: false,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý bàn'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _onAddTable,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text('Lỗi: $_error'))
              : GridView.builder(
                  padding: const EdgeInsets.all(16.0),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 1.5,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                  ),
                  itemCount: _tables.length,
                  itemBuilder: (context, index) {
                    final table = _tables[index];
                    return Card(
                      elevation: 4,
                      child: InkWell(
                        onTap: () => _onTableTap(table),
                        child: Container(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.table_bar,
                                size: 48,
                                color: Colors.green,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                table.name,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                table.location,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
