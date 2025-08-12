import 'package:flutter/material.dart';
import 'add_table_screen.dart';
import 'table_detail_screen.dart';
import '../services/api_service.dart';
import '../models/table.dart';
import '../models/category.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedFloor = 0;
  int _selectedCategory = 0;
  List<TableModel> _tables = [];
  bool _isLoading = true;
  String? _error;
  List<CategoryModel> categories = [];

  @override
  void initState() {
    super.initState();
    _fetchTables();
    _fetchCategories();
  }

  Future<void> _fetchTables() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final tables = await ApiService().fetchTables();
      if (!mounted) return;
      setState(() {
        _tables = tables;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _fetchCategories() async {
    try {
      final fetched = await ApiService().fetchCategories();
      if (!mounted) return;
      setState(() {
        categories = fetched;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi tải danh mục: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredTables = _tables.where((table) {
      if (_selectedFloor == 0) return table.location == 'Tầng 1';
      if (_selectedFloor == 1) return table.location == 'Tầng 2';
      return table.location == 'Take away';
    }).toList();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Pao Coffee'),
              Text(
                'Xin chào admin Nguyễn Hạnh Phương',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white.withOpacity(0.8),
                ),
              ),
            ],
          ),
          backgroundColor: const Color(0xFF026838),
          foregroundColor: Colors.white,
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Quản lý bàn'),
              Tab(text: 'Quản lý món'),
            ],
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
          ),
        ),
        body: TabBarView(
          children: [
            _buildTableManagement(filteredTables),
            _buildMenuManagement(),
          ],
        ),
      ),
    );
  }

  Widget _buildTableManagement(List<TableModel> filteredTables) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () => setState(() => _selectedFloor = 0),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _selectedFloor == 0
                        ? const Color(0xFF026838)
                        : Colors.grey[300],
                    foregroundColor:
                        _selectedFloor == 0 ? Colors.white : Colors.black,
                  ),
                  child: const Text('Tầng 1'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => setState(() => _selectedFloor = 1),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _selectedFloor == 1
                        ? const Color(0xFF026838)
                        : Colors.grey[300],
                    foregroundColor:
                        _selectedFloor == 1 ? Colors.white : Colors.black,
                  ),
                  child: const Text('Tầng 2'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => setState(() => _selectedFloor = 2),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _selectedFloor == 2
                        ? const Color(0xFF026838)
                        : Colors.grey[300],
                    foregroundColor:
                        _selectedFloor == 2 ? Colors.white : Colors.black,
                  ),
                  child: const Text('Take away'),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : GridView.builder(
                  padding: const EdgeInsets.all(16.0),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    childAspectRatio: 1,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                  ),
                  itemCount: filteredTables.length + 1,
                  itemBuilder: (context, index) {
                    if (index == filteredTables.length) {
                      return _buildAddTableButton();
                    }
                    final table = filteredTables[index];
                    String statusText = '';
                    Color statusColor = Colors.grey;
                    if (table.status == 'Occupied') {
                      statusText = 'Đang sử dụng';
                      statusColor = Colors.green;
                    } else if (table.status == 'Available') {
                      statusText = 'Bàn trống';
                      statusColor = Colors.grey;
                    } else {
                      statusText = table.status ?? '';
                    }
                    return GestureDetector(
                      onTap: () async {
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => TableDetailScreen(
                              tableModel: table,
                              isNewTable: false,
                            ),
                          ),
                        );
                        // Nếu result trả về updatedTable, cập nhật lại danh sách _tables
                        if (result != null && result is TableModel) {
                          setState(() {
                            int idx = _tables
                                .indexWhere((t) => t.tableID == result.tableID);
                            if (idx != -1) {
                              _tables[idx] = result;
                            }
                          });
                        }
                        // Nếu result trả về deletedTableId, xóa bàn khỏi danh sách
                        if (result != null &&
                            result is Map &&
                            result['deletedTableId'] != null) {
                          setState(() {
                            _tables.removeWhere(
                                (t) => t.tableID == result['deletedTableId']);
                          });
                        }
                      },
                      child: Card(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.table_bar,
                                size: 48,
                                color: table.status == 'Occupied'
                                    ? Colors.green
                                    : Colors.grey),
                            const SizedBox(height: 8),
                            Text(table.name,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold)),
                            const SizedBox(height: 4),
                            Text(
                              statusText,
                              style: TextStyle(
                                color: statusColor,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildAddTableButton() {
    String suffix = _selectedFloor == 0
        ? 'A'
        : _selectedFloor == 1
            ? 'B'
            : 'C';
    int newTableNumber =
        _tables.length + 1; // Số bàn mới dựa trên danh sách hiện tại
    String tableName = _selectedFloor == 2
        ? 'Đơn $newTableNumber$suffix'
        : 'Bàn $newTableNumber$suffix';
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: () async {
          final createdTable = await Navigator.push<TableModel>(
            context,
            MaterialPageRoute(
              builder: (context) => AddTableScreen(
                tableNumber: tableName,
                floor: _selectedFloor,
              ),
              settings: RouteSettings(arguments: _tables),
            ),
          );
          if (createdTable != null) {
            setState(() {
              _tables.add(createdTable);
            });
          }
        },
        child: const Center(
          child: Icon(
            Icons.add,
            size: 40,
            color: Color(0xFF026838),
          ),
        ),
      ),
    );
  }

  Widget _buildMenuManagement() {
    final hasCategory = categories.isNotEmpty;
    final validCategoryIndex = hasCategory &&
        _selectedCategory >= 0 &&
        _selectedCategory < categories.length;
    return Column(
      children: [
        // Thanh tìm kiếm
        Container(
          padding: const EdgeInsets.all(16.0),
          child: TextField(
            decoration: InputDecoration(
              hintText: 'Tìm kiếm món...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
        // Danh mục món cuộn ngang
        SizedBox(
          height: 100,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: categories.length + 1,
            itemBuilder: (context, index) {
              if (index == categories.length) {
                return _buildAddCategoryButton();
              }
              return _buildCategoryButton(index);
            },
          ),
        ),
        // Danh sách món
        Expanded(
          child: validCategoryIndex
              ? _buildItemList(categories[_selectedCategory])
              : Center(
                  child: Text('Hãy thêm danh mục để bắt đầu quản lý món!')),
        ),
      ],
    );
  }

  Widget _buildItemList(CategoryModel category) {
    return Column(
      children: [
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (Widget child, Animation<double> animation) {
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0.05, 0),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              );
            },
            child: ListView.builder(
              key: ValueKey<int>(_selectedCategory),
              itemCount: category.items.length + 1,
              padding: const EdgeInsets.all(16),
              itemBuilder: (context, index) {
                if (index == category.items.length) {
                  return Card(
                    margin: const EdgeInsets.only(bottom: 16),
                    child: InkWell(
                      onTap: () {
                        _showAddProductDialog(categories.indexOf(category));
                      },
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.add_circle_outline,
                              color: const Color(0xFF026838),
                              size: 24,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Thêm món mới vào ${category.name}',
                              style: TextStyle(
                                color: const Color(0xFF026838),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }
                final item = category.items[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: ListTile(
                    leading: Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(8),
                        image:
                            item.imageUrl != null && item.imageUrl!.isNotEmpty
                                ? DecorationImage(
                                    image: NetworkImage(item.imageUrl!),
                                    fit: BoxFit.cover,
                                  )
                                : null,
                      ),
                      child: item.imageUrl == null || item.imageUrl!.isEmpty
                          ? const Icon(Icons.restaurant)
                          : null,
                    ),
                    title: Text(item.name),
                    subtitle: Text('Giá: ${item.price}'),
                    trailing: PopupMenuButton<String>(
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: 'edit',
                          child: Text('Chỉnh sửa'),
                        ),
                        const PopupMenuItem(
                          value: 'delete',
                          child: Text('Xóa'),
                        ),
                      ],
                      onSelected: (value) {
                        if (value == 'edit') {
                          _editItem(_selectedCategory, index);
                        } else if (value == 'delete') {
                          _deleteItem(_selectedCategory, index);
                        }
                      },
                    ),
                    onTap: () {
                      // TODO: Xử lý khi nhấn vào món nếu muốn
                    },
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _showAddProductDialog(int categoryIndex) async {
    final nameController = TextEditingController();
    final priceController = TextEditingController();
    XFile? pickedImage;
    final picker = ImagePicker();
    bool isLoading = false;
    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text('Thêm món mới'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: InputDecoration(labelText: 'Tên món'),
                    ),
                    TextField(
                      controller: priceController,
                      decoration: InputDecoration(labelText: 'Giá bán'),
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 8),
                    if (pickedImage != null)
                      Image.file(File(pickedImage!.path), height: 100),
                    ElevatedButton.icon(
                      icon: Icon(Icons.image),
                      label: Text(pickedImage == null ? 'Chọn ảnh' : 'Đổi ảnh'),
                      onPressed: () async {
                        final XFile? image =
                            await picker.pickImage(source: ImageSource.gallery);
                        if (image != null) {
                          setState(() => pickedImage = image);
                        }
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('Hủy'),
                ),
                ElevatedButton(
                  onPressed: isLoading
                      ? null
                      : () async {
                          final name = nameController.text.trim();
                          final price =
                              double.tryParse(priceController.text.trim()) ?? 0;
                          if (name.isEmpty || price <= 0) return;
                          setState(() => isLoading = true);
                          String? imageUrl;
                          if (pickedImage != null) {
                            imageUrl =
                                await ApiService().uploadImage(pickedImage!);
                          }
                          await ApiService().addProduct(
                            name: name,
                            price: price,
                            imageUrl: imageUrl,
                            categoryID: categories[categoryIndex].categoryID,
                          );
                          setState(() => isLoading = false);
                          Navigator.pop(context);
                          _fetchCategories();
                        },
                  child: isLoading ? CircularProgressIndicator() : Text('Thêm'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showAddItemDialog(int categoryIndex) {
    // TODO: Hiển thị dialog thêm món mới vào danh mục
    // Ví dụ: showDialog hoặc chuyển sang EditItemScreen
    print('Thêm món mới vào danh mục: ${categories[categoryIndex].name}');
  }

  void _editItem(int categoryIndex, int itemIndex) {
    // TODO: Sửa món trong danh mục
    print('Sửa món: ${categories[categoryIndex].items[itemIndex].name}');
  }

  void _deleteItem(int categoryIndex, int itemIndex) {
    // TODO: Xóa món trong danh mục
    print('Xóa món: ${categories[categoryIndex].items[itemIndex].name}');
  }

  Future<void> _showCategoryDialog(
      {CategoryModel? category,
      required Function(CategoryModel) onSubmit}) async {
    final nameController = TextEditingController(text: category?.name ?? '');
    final isEdit = category != null;
    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(isEdit ? 'Chỉnh sửa danh mục' : 'Thêm danh mục'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Tên danh mục'),
                inputFormatters: [], // Cho phép nhập mọi ký tự Unicode (gõ tiếng Việt có dấu)
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Hủy'),
            ),
            ElevatedButton(
              onPressed: () {
                if (nameController.text.trim().isEmpty) return;
                final newCategory = CategoryModel(
                  categoryID: category?.categoryID ?? 0,
                  name: nameController.text.trim(),
                  icon: null, // Không dùng icon nữa
                  items: category?.items ?? [],
                );
                onSubmit(newCategory);
                Navigator.pop(context);
              },
              child: Text(isEdit ? 'Lưu' : 'Thêm'),
            ),
          ],
        );
      },
    );
  }

  void _showAddCategoryDialog() {
    _showCategoryDialog(onSubmit: (newCategory) async {
      try {
        final created = await ApiService().createCategory(newCategory);
        setState(() {
          categories.add(created);
        });
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi thêm danh mục: $e')),
        );
      }
    });
  }

  void _editCategory(int categoryIndex) {
    final category = categories[categoryIndex];
    _showCategoryDialog(
      category: category,
      onSubmit: (editedCategory) async {
        try {
          // Gửi đúng toàn bộ thông tin danh mục (bao gồm cả items nếu cần)
          final updated = await ApiService().updateCategory(
            CategoryModel(
              categoryID: category.categoryID,
              name: editedCategory.name,
              icon: null, // Không dùng icon nữa
              items: category.items, // giữ nguyên danh sách món
            ),
          );
          setState(() {
            categories[categoryIndex] = updated;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Cập nhật danh mục thành công!')),
          );
        } catch (e) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Lỗi sửa danh mục: $e')),
          );
        }
      },
    );
  }

  void _deleteCategory(int categoryIndex) async {
    final category = categories[categoryIndex];
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xóa danh mục'),
        content: Text('Bạn có chắc muốn xóa danh mục "${category.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      try {
        await ApiService().deleteCategory(category.categoryID);
        setState(() {
          categories.removeAt(categoryIndex);
        });
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi xóa danh mục: $e')),
        );
      }
    }
  }

  Widget _buildAddCategoryButton() {
    return Padding(
      padding: const EdgeInsets.only(right: 16),
      child: InkWell(
        onTap: _showAddCategoryDialog,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: const Color(0xFF026838),
                  width: 2,
                  style: BorderStyle.solid,
                ),
              ),
              child: const Icon(
                Icons.add,
                size: 30,
                color: Color(0xFF026838),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Thêm danh mục',
              style: TextStyle(fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryButton(int index) {
    if (categories.isEmpty || index < 0 || index >= categories.length) {
      return const SizedBox.shrink();
    }
    final bool isSelected = _selectedCategory == index;
    return Padding(
      padding: const EdgeInsets.only(right: 16),
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedCategory = index;
          });
        },
        onLongPress: () {
          showModalBottomSheet(
            context: context,
            builder: (context) {
              return SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ListTile(
                      leading: const Icon(Icons.edit),
                      title: const Text('Chỉnh sửa'),
                      onTap: () {
                        Navigator.pop(context);
                        _editCategory(index);
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.delete),
                      title: const Text('Xóa'),
                      onTap: () {
                        Navigator.pop(context);
                        _deleteCategory(index);
                      },
                    ),
                  ],
                ),
              );
            },
          );
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color:
                      isSelected ? const Color(0xFF026838) : Colors.transparent,
                  width: 2,
                  style: BorderStyle.solid,
                ),
              ),
              child: Icon(
                Icons.category,
                size: 30,
                color: isSelected ? Colors.white : const Color(0xFF026838),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              categories[index].name,
              style: TextStyle(
                fontSize: 12,
                color: isSelected ? const Color(0xFF026838) : Colors.black,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
