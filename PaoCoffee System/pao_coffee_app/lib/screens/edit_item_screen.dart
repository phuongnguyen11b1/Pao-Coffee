import 'package:flutter/material.dart';

class EditItemScreen extends StatefulWidget {
  final String? itemName;
  final int? price;
  final String? imageUrl;
  final int categoryIndex;
  final int? itemIndex; // null nếu là thêm món mới

  const EditItemScreen({
    super.key,
    this.itemName,
    this.price,
    this.imageUrl,
    required this.categoryIndex,
    this.itemIndex,
  });

  @override
  State<EditItemScreen> createState() => _EditItemScreenState();
}

class _EditItemScreenState extends State<EditItemScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  String? _imageUrl;

  @override
  void initState() {
    super.initState();
    _nameController.text = widget.itemName ?? '';
    _priceController.text = widget.price?.toString() ?? '';
    _imageUrl = widget.imageUrl;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.itemIndex == null ? 'Chi tiết món' : 'Chỉnh sửa món',
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF026838),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Phần ảnh món
              Center(
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(8),
                    image: _imageUrl != null
                        ? DecorationImage(
                            image: NetworkImage(_imageUrl!),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: _imageUrl == null
                      ? const Icon(
                          Icons.restaurant,
                          size: 64,
                          color: Colors.grey,
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 16),

              // Nút chọn ảnh và xóa ảnh
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton.icon(
                    onPressed: () {
                      // TODO: Implement image selection
                    },
                    icon: const Icon(Icons.photo_library),
                    label: const Text('Chọn ảnh mới'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF026838),
                      foregroundColor: Colors.white,
                    ),
                  ),
                  if (_imageUrl != null) ...[
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: () {
                        setState(() {
                          _imageUrl = null;
                        });
                      },
                      icon: const Icon(Icons.delete),
                      label: const Text('Xóa ảnh'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 24),

              // Text fields
              TextField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'Tên món',
                  hintText: 'Nhập tên món',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _priceController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Giá',
                  hintText: 'Nhập giá món',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  suffixText: 'đ',
                ),
              ),
              const SizedBox(height: 24),

              // Buttons
              Row(
                children: [
                  if (widget.itemIndex != null)
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          // Show delete confirmation dialog
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('Xóa món'),
                              content: const Text(
                                  'Bạn có chắc chắn muốn xóa món này?'),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text('Hủy'),
                                ),
                                TextButton(
                                  onPressed: () {
                                    Navigator.pop(context); // Close dialog
                                    Navigator.pop(context,
                                        'delete'); // Return delete action
                                  },
                                  style: TextButton.styleFrom(
                                      foregroundColor: Colors.red),
                                  child: const Text('Xóa'),
                                ),
                              ],
                            ),
                          );
                        },
                        icon: const Icon(Icons.delete),
                        label: const Text('Xóa món'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                  if (widget.itemIndex != null) const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        if (_nameController.text.isNotEmpty &&
                            _priceController.text.isNotEmpty) {
                          Navigator.pop(context, {
                            'name': _nameController.text,
                            'price': int.parse(_priceController.text),
                            'imageUrl': _imageUrl,
                          });
                        }
                      },
                      icon: const Icon(Icons.save),
                      label: const Text('Lưu thay đổi'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF026838),
                        foregroundColor: Colors.white,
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
  }
}
