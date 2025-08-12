import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class StaffScreen extends StatefulWidget {
  const StaffScreen({super.key});

  @override
  State<StaffScreen> createState() => _StaffScreenState();
}

class _StaffScreenState extends State<StaffScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  List<UserModel> _users = [];
  bool _isLoading = true;
  UserModel? _currentUser;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _fetchUsers();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is UserModel) {
      _currentUser = args;
    }
  }

  Future<void> _fetchUsers() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final response = await http.get(Uri.parse('${ApiService.baseUrl}/User'));
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        setState(() {
          _users = data.map((e) => UserModel.fromJson(e)).toList();
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý nhân sự'),
        backgroundColor: const Color(0xFF026838),
        foregroundColor: Colors.white,
        actions: [
          if (_currentUser?.role == 'Quản lý')
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AddStaffScreen(),
                  ),
                );
                if (result == true) {
                  _fetchUsers();
                }
              },
            ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          indicatorWeight: 3,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white.withOpacity(0.7),
          tabs: const [
            Tab(text: 'Danh sách nhân sự'),
            Tab(text: 'Tài khoản cá nhân'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildStaffList(),
          _buildPersonalAccount(),
        ],
      ),
    );
  }

  void _showEditStaffDialog(Map<String, String> staff) {
    final TextEditingController nameController =
        TextEditingController(text: staff['name']);
    final TextEditingController phoneController =
        TextEditingController(text: staff['phone']);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Chỉnh sửa thông tin'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Mã nhân viên: ${staff['id']}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF026838),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Tên nhân viên',
                  border: OutlineInputBorder(),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Color(0xFF026838)),
                  ),
                  labelStyle: TextStyle(color: Color(0xFF026838)),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: phoneController,
                decoration: const InputDecoration(
                  labelText: 'Số điện thoại',
                  border: OutlineInputBorder(),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Color(0xFF026838)),
                  ),
                  labelStyle: TextStyle(color: Color(0xFF026838)),
                ),
                keyboardType: TextInputType.phone,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Hủy',
              style: TextStyle(color: Colors.grey),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              // TODO: Xử lý cập nhật thông tin
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF026838),
            ),
            child: const Text('Lưu'),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmDialog(Map<String, String> staff) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: Text(
          'Bạn có chắc chắn muốn xóa tài khoản của nhân viên ${staff['name']} không?',
          style: const TextStyle(fontSize: 16),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Hủy',
              style: TextStyle(color: Colors.grey),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              // TODO: Xử lý xóa nhân viên
              Navigator.pop(context);
              Navigator.pop(context); // Quay về màn hình danh sách
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFF026838),
              side: const BorderSide(
                color: Color(0xFF026838),
                width: 1,
              ),
            ),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
  }

  Widget _buildStaffList() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: _users.length,
      itemBuilder: (context, index) {
        final staff = _users[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 16.0),
          child: ListTile(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => StaffDetailScreen(
                      staff: staff, currentUser: _currentUser),
                ),
              );
            },
            leading: CircleAvatar(
              radius: 30,
              backgroundColor: const Color(0xFF026838).withOpacity(0.1),
              child: Text(
                '#${(staff.userID ?? (index + 1)).toString().padLeft(4, '0')}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF026838),
                ),
              ),
            ),
            title: Text(
              staff.fullName,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text(
                  'Mã nhân viên: #${(staff.userID ?? (index + 1)).toString().padLeft(4, '0')}',
                  style: const TextStyle(fontSize: 14),
                ),
                Text(
                  'Số điện thoại: ${staff.phone}',
                  style: const TextStyle(fontSize: 14),
                ),
                Row(
                  children: [
                    const Text(
                      'Chức vụ: ',
                      style: TextStyle(fontSize: 14),
                    ),
                    Text(
                      staff.role,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF026838),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPersonalAccount() {
    final user = _currentUser;
    if (user == null) {
      return const Center(child: Text('Không có thông tin tài khoản!'));
    }
    final TextEditingController nameController =
        TextEditingController(text: user.fullName);
    final TextEditingController phoneController =
        TextEditingController(text: user.phone);
    final TextEditingController birthController = TextEditingController(
        text: user.birthDate != null
            ? '${user.birthDate!.day.toString().padLeft(2, '0')}/${user.birthDate!.month.toString().padLeft(2, '0')}/${user.birthDate!.year.toString().padLeft(4, '0')}'
            : '');
    final TextEditingController genderController =
        TextEditingController(text: user.gender ?? 'Nam');
    bool isEditing = false;
    return StatefulBuilder(
      builder: (context, setState) {
        return Scaffold(
          resizeToAvoidBottomInset: true,
          body: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.only(
                left: 16.0,
                right: 16.0,
                top: 16.0,
                bottom: MediaQuery.of(context).viewInsets.bottom + 16.0,
              ),
              child: Column(
                children: [
                  // Avatar và thông tin cơ bản
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 40,
                            backgroundColor:
                                const Color(0xFF026838).withOpacity(0.1),
                            child: const Icon(
                              Icons.person,
                              size: 40,
                              color: Color(0xFF026838),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                isEditing
                                    ? TextFormField(
                                        controller: nameController,
                                        decoration: const InputDecoration(
                                          labelText: 'Họ và tên',
                                          border: OutlineInputBorder(),
                                        ),
                                        style: const TextStyle(fontSize: 14),
                                      )
                                    : Text(
                                        user.fullName,
                                        style: const TextStyle(
                                          fontSize: 22,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                const SizedBox(height: 4),
                                Text(
                                  'ID: #${(user.userID ?? '').toString().padLeft(4, '0')}',
                                  style: const TextStyle(fontSize: 14),
                                ),
                                // Hiển thị chức vụ
                                Text(
                                  user.role,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    color: Color(0xFF026838),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Thông tin chi tiết
                  Card(
                    child: Column(
                      children: [
                        _buildEditableInfoTile(
                          'Số điện thoại',
                          phoneController,
                          Icons.phone,
                          isEditing,
                          keyboardType: TextInputType.phone,
                        ),
                        _buildEditableInfoTile(
                          'Mật khẩu',
                          TextEditingController(text: '******'),
                          Icons.lock,
                          false,
                        ),
                        const Divider(height: 1),
                        // Sửa lại chọn ngày sinh không bị out khỏi chế độ chỉnh sửa
                        ListTile(
                          leading: const Icon(Icons.calendar_today,
                              color: Color(0xFF026838), size: 28),
                          title: const Text('Ngày sinh',
                              style: TextStyle(
                                  fontSize: 14, color: Colors.black87)),
                          trailing: isEditing
                              ? SizedBox(
                                  width: 200,
                                  child: TextFormField(
                                    controller: birthController,
                                    readOnly: true,
                                    style: const TextStyle(fontSize: 14),
                                    onTap: () async {
                                      final picked = await showDatePicker(
                                        context: context,
                                        initialDate: user.birthDate ??
                                            DateTime(2000, 1, 1),
                                        firstDate: DateTime(1950),
                                        lastDate: DateTime.now(),
                                      );
                                      if (picked != null) {
                                        setState(() {
                                          birthController.text =
                                              '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year.toString().padLeft(4, '0')}';
                                        });
                                      }
                                    },
                                    decoration: const InputDecoration(
                                      isDense: true,
                                      contentPadding: EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 8),
                                    ),
                                  ),
                                )
                              : Text(
                                  birthController.text,
                                  style: const TextStyle(
                                    color: Color(0xFF026838),
                                    fontWeight: FontWeight.w500,
                                    fontSize: 14,
                                  ),
                                ),
                        ),
                        ListTile(
                          leading: const Icon(Icons.people,
                              color: Color(0xFF026838), size: 28),
                          title: const Text('Giới tính',
                              style: TextStyle(
                                  fontSize: 14, color: Colors.black87)),
                          trailing: isEditing
                              ? SizedBox(
                                  width: 200,
                                  child: DropdownButtonFormField<String>(
                                    value: genderController.text,
                                    items: ['Nam', 'Nữ'].map((String gender) {
                                      return DropdownMenuItem(
                                        value: gender,
                                        child: Text(gender,
                                            style:
                                                const TextStyle(fontSize: 14)),
                                      );
                                    }).toList(),
                                    onChanged: (String? newValue) {
                                      if (newValue != null) {
                                        setState(() {
                                          genderController.text = newValue;
                                        });
                                      }
                                    },
                                    decoration: const InputDecoration(
                                        isDense: true,
                                        contentPadding: EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 8)),
                                  ),
                                )
                              : Text(
                                  genderController.text,
                                  style: const TextStyle(
                                    color: Color(0xFF026838),
                                    fontWeight: FontWeight.w500,
                                    fontSize: 14,
                                  ),
                                ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Nút chỉnh sửa/lưu và đăng xuất
                  Column(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            if (isEditing) {
                              try {
                                DateTime? newBirthDate;
                                if (birthController.text.isNotEmpty) {
                                  final parts = birthController.text.split('/');
                                  if (parts.length == 3) {
                                    newBirthDate = DateTime(
                                      int.parse('20${parts[2]}'),
                                      int.parse(parts[1]),
                                      int.parse(parts[0]),
                                    );
                                  }
                                }
                                await ApiService().updateUser(
                                  user.copyWith(
                                    fullName: nameController.text.trim(),
                                    phone: phoneController.text.trim(),
                                    birthDate: newBirthDate,
                                    gender: genderController.text.trim(),
                                  ),
                                );
                                setState(() {
                                  isEditing = false;
                                });
                                // Reload lại user mới nhất từ API
                                final updatedUser = await ApiService()
                                    .login(user.phone, user.password);
                                if (updatedUser != null) {
                                  setState(() {
                                    _currentUser = updatedUser;
                                  });
                                }
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Đã cập nhật thông tin'),
                                    backgroundColor: Color(0xFF026838),
                                  ),
                                );
                              } catch (e) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Lỗi: $e'),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                              }
                            } else {
                              setState(() {
                                isEditing = true;
                              });
                            }
                          },
                          icon: Icon(isEditing ? Icons.save : Icons.edit),
                          label:
                              Text(isEditing ? 'Lưu thông tin' : 'Chỉnh sửa'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF026838),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (context) {
                                final oldPassController =
                                    TextEditingController();
                                final newPassController =
                                    TextEditingController();
                                final confirmPassController =
                                    TextEditingController();
                                bool isLoading = false;
                                return StatefulBuilder(
                                  builder: (context, setState) => AlertDialog(
                                    title: const Text('Đổi mật khẩu'),
                                    content: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        TextFormField(
                                          controller: oldPassController,
                                          obscureText: true,
                                          decoration: const InputDecoration(
                                            labelText: 'Mật khẩu hiện tại',
                                            border: OutlineInputBorder(),
                                          ),
                                        ),
                                        const SizedBox(height: 12),
                                        TextFormField(
                                          controller: newPassController,
                                          obscureText: true,
                                          decoration: const InputDecoration(
                                            labelText: 'Mật khẩu mới',
                                            border: OutlineInputBorder(),
                                          ),
                                        ),
                                        const SizedBox(height: 12),
                                        TextFormField(
                                          controller: confirmPassController,
                                          obscureText: true,
                                          decoration: const InputDecoration(
                                            labelText: 'Nhập lại mật khẩu mới',
                                            border: OutlineInputBorder(),
                                          ),
                                        ),
                                      ],
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(context),
                                        child: const Text('Hủy'),
                                      ),
                                      ElevatedButton(
                                        onPressed: isLoading
                                            ? null
                                            : () async {
                                                if (newPassController.text !=
                                                    confirmPassController
                                                        .text) {
                                                  ScaffoldMessenger.of(context)
                                                      .showSnackBar(
                                                    const SnackBar(
                                                      content: Text(
                                                          'Mật khẩu mới không khớp!'),
                                                      backgroundColor:
                                                          Colors.red,
                                                    ),
                                                  );
                                                  return;
                                                }
                                                setState(
                                                    () => isLoading = true);
                                                final ok = await ApiService()
                                                    .changePassword(
                                                  userID: user.userID!,
                                                  oldPassword:
                                                      oldPassController.text,
                                                  newPassword:
                                                      newPassController.text,
                                                );
                                                setState(
                                                    () => isLoading = false);
                                                if (ok) {
                                                  setState(() {
                                                    _currentUser = user.copyWith(
                                                        password:
                                                            newPassController
                                                                .text);
                                                  });
                                                  Navigator.pop(context);
                                                  ScaffoldMessenger.of(context)
                                                      .showSnackBar(
                                                    const SnackBar(
                                                      content: Text(
                                                          'Đổi mật khẩu thành công!'),
                                                      backgroundColor:
                                                          Color(0xFF026838),
                                                    ),
                                                  );
                                                } else {
                                                  ScaffoldMessenger.of(context)
                                                      .showSnackBar(
                                                    const SnackBar(
                                                      content: Text(
                                                          'Mật khẩu hiện tại không đúng!'),
                                                      backgroundColor:
                                                          Colors.red,
                                                    ),
                                                  );
                                                }
                                              },
                                        child: isLoading
                                            ? const SizedBox(
                                                width: 20,
                                                height: 20,
                                                child:
                                                    CircularProgressIndicator(
                                                        strokeWidth: 2))
                                            : const Text('Xác nhận'),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            );
                          },
                          icon: const Icon(Icons.lock_reset),
                          label: const Text('Đổi mật khẩu'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: const Color(0xFF026838),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25),
                              side: const BorderSide(
                                color: Color(0xFF026838),
                                width: 1,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            // Hiển thị hộp thoại xác nhận
                            showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text('Xác nhận đăng xuất'),
                                content: const Text(
                                  'Bạn có chắc chắn muốn đăng xuất?',
                                  style: TextStyle(fontSize: 16),
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text(
                                      'Hủy',
                                      style: TextStyle(color: Colors.grey),
                                    ),
                                  ),
                                  ElevatedButton(
                                    onPressed: () {
                                      Navigator.pop(context); // Đóng hộp thoại
                                      Navigator.pushNamedAndRemoveUntil(
                                        context,
                                        '/',
                                        (route) => false,
                                      );
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF026838),
                                      foregroundColor: Colors.white,
                                    ),
                                    child: const Text(
                                      'Đăng xuất',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                          icon: const Icon(Icons.logout),
                          label: const Text('Đăng xuất'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: const Color(0xFF026838),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25),
                              side: const BorderSide(
                                color: Color(0xFF026838),
                                width: 1,
                              ),
                            ),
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
  }

  Widget _buildEditableInfoTile(
    String title,
    TextEditingController controller,
    IconData icon,
    bool isEditing, {
    TextInputType? keyboardType,
  }) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFF026838), size: 28),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          color: Colors.black87,
        ),
      ),
      trailing: isEditing
          ? SizedBox(
              width: 200,
              child: TextFormField(
                controller: controller,
                keyboardType: keyboardType,
                style: const TextStyle(fontSize: 14),
                decoration: const InputDecoration(
                  isDense: true,
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                ),
              ),
            )
          : Text(
              controller.text,
              style: const TextStyle(
                color: Color(0xFF026838),
                fontWeight: FontWeight.w500,
                fontSize: 14,
              ),
            ),
    );
  }

  String _getPosition(int index) {
    final positions = ['Phục vụ', 'Thu ngân', 'Đầu bếp', 'Quản lý'];
    return positions[index % positions.length];
  }

  String _getShift(int index) {
    final shifts = ['Sáng (6h-14h)', 'Chiều (14h-22h)', 'Tối (22h-6h)'];
    return shifts[index % shifts.length];
  }
}

class StaffDetailScreen extends StatefulWidget {
  final UserModel staff;
  final UserModel? currentUser;

  const StaffDetailScreen({super.key, required this.staff, this.currentUser});

  @override
  State<StaffDetailScreen> createState() => _StaffDetailScreenState();
}

class _StaffDetailScreenState extends State<StaffDetailScreen> {
  bool _isDeleting = false;
  UserModel? get _currentUser => widget.currentUser;

  @override
  Widget build(BuildContext context) {
    final staff = widget.staff;
    bool isActive = staff.isActive ?? true;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chi tiết nhân viên'),
        backgroundColor: const Color(0xFF026838),
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 20),

            // Avatar
            CircleAvatar(
              radius: 50,
              backgroundColor: const Color(0xFF026838).withOpacity(0.1),
              child: const Icon(
                Icons.person,
                size: 50,
                color: Color(0xFF026838),
              ),
            ),
            const SizedBox(height: 20),
            // Thông tin cơ bản
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  // Toggle Online
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('Online',
                            style: TextStyle(
                                fontSize: 14,
                                color: Color(0xFF026838),
                                fontWeight: FontWeight.bold)),
                        const SizedBox(width: 8),
                        StatefulBuilder(
                          builder: (context, setStateSB) => Transform.scale(
                            scale: 0.8,
                            child: Switch(
                              value: isActive,
                              onChanged: (_currentUser?.role == 'Quản lý')
                                  ? (value) async {
                                      setStateSB(() => isActive = value);
                                      try {
                                        await ApiService()
                                            .updateUserActiveStatus(
                                                staff.userID!, value);
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            content: Text(value
                                                ? 'Tài khoản đang Online'
                                                : 'Tài khoản đã Offline'),
                                            backgroundColor: value
                                                ? Colors.green
                                                : Colors.red,
                                          ),
                                        );
                                      } catch (e) {
                                        setStateSB(() => isActive = !value);
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            content: Text('Lỗi: $e'),
                                            backgroundColor: Colors.red,
                                          ),
                                        );
                                      }
                                    }
                                  : null,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  _buildInfoRow('Tên nhân viên:', staff.fullName),
                  _buildInfoRow('Số điện thoại:', staff.phone),
                  _buildInfoRow('Chức vụ:', staff.role),
                  _buildInfoRow('Mã nhân viên:',
                      '#${(staff.userID ?? '').toString().padLeft(4, '0')}'),
                  _buildInfoRow(
                      'Ngày sinh:',
                      staff.birthDate != null
                          ? '${staff.birthDate!.day.toString().padLeft(2, '0')}/${staff.birthDate!.month.toString().padLeft(2, '0')}/${staff.birthDate!.year.toString().substring(2)}'
                          : ''),
                  _buildInfoRow('Giới tính:', staff.gender ?? ''),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Nút xóa tài khoản
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              width: double.infinity,
              child: ElevatedButton(
                onPressed: (_isDeleting ||
                        _currentUser?.role != 'Quản lý' ||
                        staff.role == 'Quản lý' ||
                        staff.userID == _currentUser?.userID)
                    ? null
                    : () async {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Xác nhận xóa'),
                            content: Text(
                              'Bạn có chắc chắn muốn xóa tài khoản của nhân viên ${staff.fullName} không?',
                              style: const TextStyle(fontSize: 16),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: const Text(
                                  'Hủy',
                                  style: TextStyle(color: Colors.grey),
                                ),
                              ),
                              ElevatedButton(
                                onPressed: () => Navigator.pop(context, true),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: const Color(0xFF026838),
                                  side: const BorderSide(
                                    color: Color(0xFF026838),
                                    width: 1,
                                  ),
                                ),
                                child: const Text('Xóa'),
                              ),
                            ],
                          ),
                        );
                        if (confirm == true) {
                          setState(() {
                            _isDeleting = true;
                          });
                          try {
                            await ApiService().deleteUser(staff.userID!);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Đã xóa tài khoản!'),
                                backgroundColor: Color(0xFF026838),
                              ),
                            );
                            Navigator.pop(context, true); // Quay về danh sách
                          } catch (e) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Lỗi: $e'),
                                backgroundColor: Colors.red,
                              ),
                            );
                          } finally {
                            setState(() {
                              _isDeleting = false;
                            });
                          }
                        }
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF026838),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  side: const BorderSide(
                    color: Color(0xFF026838),
                    width: 1,
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'Xóa tài khoản',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black87,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class AddStaffScreen extends StatefulWidget {
  const AddStaffScreen({super.key});

  @override
  State<AddStaffScreen> createState() => _AddStaffScreenState();
}

class _AddStaffScreenState extends State<AddStaffScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _birthController = TextEditingController();
  String _selectedGender = 'Nam';
  String _selectedPosition = 'Nhân viên';

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _birthController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Thêm nhân viên mới'),
        backgroundColor: const Color(0xFF026838),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar placeholder
              Center(
                child: CircleAvatar(
                  radius: 50,
                  backgroundColor: const Color(0xFF026838).withOpacity(0.1),
                  child: const Icon(
                    Icons.person_add,
                    size: 50,
                    color: Color(0xFF026838),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Thông tin cơ bản
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Thông tin cơ bản',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Họ và tên',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.person),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Vui lòng nhập họ tên';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _phoneController,
                      decoration: const InputDecoration(
                        labelText: 'Số điện thoại',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.phone),
                      ),
                      keyboardType: TextInputType.phone,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Vui lòng nhập số điện thoại';
                        }
                        if (!RegExp(r'^[0-9]{10}$').hasMatch(value)) {
                          return 'Số điện thoại không hợp lệ';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Mật khẩu',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.lock),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Vui lòng nhập mật khẩu';
                        }
                        if (value.length < 6) {
                          return 'Mật khẩu phải có ít nhất 6 ký tự';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _birthController,
                      decoration: const InputDecoration(
                        labelText: 'Ngày sinh',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.calendar_today),
                      ),
                      readOnly: true,
                      onTap: () async {
                        final DateTime? picked = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime(1950),
                          lastDate: DateTime.now(),
                        );
                        if (picked != null) {
                          setState(() {
                            _birthController.text =
                                '${picked.year.toString().padLeft(4, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
                          });
                        }
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Vui lòng chọn ngày sinh';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Thông tin công việc
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Thông tin công việc',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _selectedGender,
                      decoration: const InputDecoration(
                        labelText: 'Giới tính',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.people),
                      ),
                      items: ['Nam', 'Nữ'].map((String gender) {
                        return DropdownMenuItem(
                          value: gender,
                          child: Text(
                            gender,
                            style: const TextStyle(fontSize: 14),
                          ),
                        );
                      }).toList(),
                      onChanged: (String? newValue) {
                        if (newValue != null) {
                          setState(() {
                            _selectedGender = newValue;
                          });
                        }
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Vui lòng chọn giới tính';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _selectedPosition,
                      decoration: const InputDecoration(
                        labelText: 'Chức vụ',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.work),
                      ),
                      items: ['Nhân viên', 'Quản lý'].map((String position) {
                        return DropdownMenuItem(
                          value: position,
                          child: Text(
                            position,
                            style: const TextStyle(fontSize: 14),
                          ),
                        );
                      }).toList(),
                      onChanged: (String? newValue) {
                        if (newValue != null) {
                          setState(() {
                            _selectedPosition = newValue;
                          });
                        }
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Vui lòng chọn chức vụ';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Nút thêm nhân viên
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    if (_formKey.currentState!.validate()) {
                      try {
                        await ApiService().addUser(
                          phone: _phoneController.text.trim(),
                          password: _passwordController.text.trim(),
                          fullName: _nameController.text.trim(),
                          role: _selectedPosition,
                          birthDate: _birthController.text.isNotEmpty
                              ? DateTime.tryParse(_birthController.text)
                              : null,
                          gender: _selectedGender,
                        );
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Thêm nhân viên thành công'),
                            backgroundColor: Color(0xFF026838),
                          ),
                        );
                        Navigator.pop(
                            context, true); // Trả về true để reload danh sách
                      } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Lỗi: $e'),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF026838),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                  ),
                  child: const Text(
                    'Thêm nhân viên',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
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
