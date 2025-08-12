import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../models/table.dart';
import '../services/api_service.dart';
import 'dart:math';

class AddTableScreen extends StatefulWidget {
  final String tableNumber;
  final int floor;

  const AddTableScreen({
    super.key,
    required this.tableNumber,
    required this.floor,
  });

  @override
  State<AddTableScreen> createState() => _AddTableScreenState();
}

class _AddTableScreenState extends State<AddTableScreen> {
  late TextEditingController _tableNameController;
  late String _floorText;
  String? _qrUrl;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _tableNameController = TextEditingController(text: widget.tableNumber);
    _floorText = widget.floor == 0
        ? 'Tầng 1'
        : widget.floor == 1
            ? 'Tầng 2'
            : 'Take away';
    // Sinh mã QR bàn
    _qrUrl = 'https://demo.pao-coffee.com/menu?table=${_generateRandomQrId()}';
  }

  String _generateRandomQrId() {
    final rand = Random();
    return '${DateTime.now().millisecondsSinceEpoch}_${rand.nextInt(100000)}';
  }

  @override
  void dispose() {
    _tableNameController.dispose();
    super.dispose();
  }

  // Hàm kiểm tra tên bàn có trùng không
  bool _isTableNameDuplicate(String name, List<TableModel> tables) {
    return tables
        .any((t) => t.name.trim().toLowerCase() == name.trim().toLowerCase());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Tạo bàn mới',
          style: TextStyle(color: Colors.white),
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
                child: _qrUrl != null
                    ? QrImageView(
                        data: _qrUrl!,
                        version: QrVersions.auto,
                        size: 200.0,
                      )
                    : const Center(
                        child: Text(
                          'Chưa có mã QR',
                          style: TextStyle(fontSize: 16),
                        ),
                      ),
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
                  onPressed: () {
                    // TODO: Xử lý chỉnh sửa tên bàn
                  },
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
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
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
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isSaving
                        ? null
                        : () async {
                            // Lấy danh sách bàn hiện tại từ HomeScreen (thông qua Navigator)
                            final tables = ModalRoute.of(context)
                                    ?.settings
                                    .arguments as List<TableModel>? ??
                                [];
                            if (_isTableNameDuplicate(
                                _tableNameController.text, tables)) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text(
                                        'Tên bàn đã tồn tại trong danh sách!')),
                              );
                              return;
                            }
                            setState(() {
                              _isSaving = true;
                            });
                            final ApiService apiService = ApiService();
                            try {
                              // Gửi luôn QR đã sinh vào database
                              final newTable = TableModel(
                                tableID: 0,
                                name: _tableNameController.text,
                                location: _floorText,
                                qrCode: _qrUrl ?? '',
                              );
                              final createdTable =
                                  await apiService.createTable(newTable);
                              if (!mounted) return;
                              Navigator.of(context).pop(createdTable);
                            } catch (e) {
                              if (!mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Lỗi tạo bàn: $e')),
                              );
                            } finally {
                              if (mounted) {
                                setState(() {
                                  _isSaving = false;
                                });
                              }
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF026838),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: _isSaving
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white),
                          )
                        : const Text('Lưu chỉnh sửa'),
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
