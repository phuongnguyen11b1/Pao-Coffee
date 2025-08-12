import 'package:qr_flutter/qr_flutter.dart';
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/table.dart';

class TableDetailScreen extends StatefulWidget {
  final TableModel? tableModel;
  final bool isNewTable;

  const TableDetailScreen({
    super.key,
    this.tableModel,
    this.isNewTable = false,
  });

  @override
  State<TableDetailScreen> createState() => _TableDetailScreenState();
}

class _TableDetailScreenState extends State<TableDetailScreen> {
  late TextEditingController _tableNameController;
  late String _floorText;
  late String _qrUrl;

  @override
  void initState() {
    super.initState();
    if (widget.tableModel != null) {
      _tableNameController =
          TextEditingController(text: widget.tableModel!.name);
      _floorText = widget.tableModel!.location;
      _qrUrl = widget.tableModel!.qrCode ?? '';
    } else {
      _tableNameController = TextEditingController(text: '');
      _floorText = '';
      _qrUrl = '';
    }
  }

  @override
  void dispose() {
    _tableNameController.dispose();
    super.dispose();
  }

  void _showDeleteConfirmDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: const Text('Bạn có chắc chắn muốn xóa bàn này?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context); // Đóng dialog xác nhận
              final apiService = ApiService();
              try {
                await apiService.deleteTable(widget.tableModel!.tableID);
                if (!mounted) return;
                Navigator.pop(
                    context, {'deletedTableId': widget.tableModel!.tableID});
              } catch (e) {
                if (!mounted) return;
                Future.microtask(() {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Lỗi xóa bàn: $e')),
                    );
                  }
                });
              }
            },
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ApiService apiService = ApiService();
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          widget.isNewTable ? 'Tạo bàn mới' : 'Chi tiết bàn',
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF026838),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Mã QR bàn:',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                ),
                child: _qrUrl.isNotEmpty
                    ? QrImageView(
                        data: _qrUrl,
                        version: QrVersions.auto,
                        size: 200.0,
                      )
                    : const Center(child: Text('Không có mã QR')),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _tableNameController,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                    decoration: const InputDecoration(
                      border: UnderlineInputBorder(),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () {},
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Text(
                  'Vị trí:',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  _floorText,
                  style: const TextStyle(
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            Row(
              children: [
                if (!widget.isNewTable)
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _showDeleteConfirmDialog,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF026838),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        side: const BorderSide(
                          color: Color(0xFF026838),
                          width: 1,
                        ),
                      ),
                      child: const Text('Xóa bàn'),
                    ),
                  ),
                if (!widget.isNewTable) const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      if (widget.isNewTable) {
                        final newTable = TableModel(
                          tableID: 0, // Backend sẽ tự sinh
                          name: _tableNameController.text,
                          location: _floorText,
                          qrCode: _qrUrl,
                        );
                        print(
                            'DEBUG: Dữ liệu gửi lên backend khi tạo bàn mới: \n${newTable.toJson()}');
                        try {
                          final createdTable =
                              await apiService.createTable(newTable);
                          print('DEBUG: Bàn tạo thành công từ backend: \n${createdTable.toJson()}');
                          if (!mounted) return;
                          Navigator.of(context).pop(createdTable);
                        } catch (e) {
                          print('ERROR: Lỗi tạo bàn: $e');
                          if (!mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Lỗi tạo bàn: $e')),
                          );
                        }
                      } else {
                        // Sửa thông tin bàn
                        final updatedTable = widget.tableModel!.copyWith(
                          name: _tableNameController.text,
                          // Nếu muốn sửa vị trí, thêm dòng location: _floorText,
                          qrCode:
                              'https://demo.pao-coffee.com/menu?table=${_tableNameController.text}', // QR mới dựa trên tên bàn mới
                        );
                        try {
                          await apiService.updateTable(updatedTable);
                          if (!mounted) return;
                          Navigator.of(context).pop(
                              updatedTable); // Trả về TableModel mới cho HomeScreen cập nhật
                        } catch (e) {
                          if (!mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Lỗi cập nhật bàn: $e')),
                          );
                        }
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF026838),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child:
                        Text(widget.isNewTable ? 'Tạo bàn' : 'Lưu chỉnh sửa'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
