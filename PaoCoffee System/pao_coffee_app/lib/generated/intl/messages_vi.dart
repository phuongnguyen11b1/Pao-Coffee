// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a vi locale. All the
// messages from the main program should be duplicated here with the same
// function name.

// Ignore issues from commonly used lints in this file.
// ignore_for_file:unnecessary_brace_in_string_interps, unnecessary_new
// ignore_for_file:prefer_single_quotes,comment_references, directives_ordering
// ignore_for_file:annotate_overrides,prefer_generic_function_type_aliases
// ignore_for_file:unused_import, file_names, avoid_escaping_inner_quotes
// ignore_for_file:unnecessary_string_interpolations, unnecessary_string_escapes

import 'package:intl/intl.dart';
import 'package:intl/message_lookup_by_library.dart';

final messages = new MessageLookup();

typedef String MessageIfAbsent(String messageStr, List<dynamic> args);

class MessageLookup extends MessageLookupByLibrary {
  String get localeName => 'vi';

  static String m0(countdown) => "Bạn còn ${countdown} để hoàn tất";

  static String m1(gaDi) => "${gaDi} đi";

  static String m2(ngaySinh) =>
      "Người cao tuổi hưởng ưu đãi theo ngày đi tàu với ngày sinh từ ${ngaySinh} trở về trước";

  static String m3(soChoTrong) => "Trống ${soChoTrong} chỗ";

  static String m4(ngaySinh) =>
      "Trẻ em hưởng ưu đãi theo ngày đi tàu với ngày sinh từ ${ngaySinh} tới nay";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "back": MessageLookupByLibrary.simpleMessage("Quay lại"),
    "bookingCode": MessageLookupByLibrary.simpleMessage("Mã đặt chỗ"),
    "changDaiHon": MessageLookupByLibrary.simpleMessage("Chặng dài hơn"),
    "changeLanguage": MessageLookupByLibrary.simpleMessage("Change to English"),
    "cho": MessageLookupByLibrary.simpleMessage("Chỗ"),
    "choDangChon": MessageLookupByLibrary.simpleMessage("Chỗ đang chọn"),
    "choKhongBan": MessageLookupByLibrary.simpleMessage("Chỗ không bán"),
    "choTrong": MessageLookupByLibrary.simpleMessage("Chỗ trống"),
    "chonDoiTuong": MessageLookupByLibrary.simpleMessage("Chọn đối tượng"),
    "chonKhuyenmai": MessageLookupByLibrary.simpleMessage("Chọn khuyến mại"),
    "chonPhuongThucThanhToan": MessageLookupByLibrary.simpleMessage(
      "Vui lòng chọn phương thức toán để hoàn tất đơn hàng",
    ),
    "chonVeChieuVeKhuHoi": MessageLookupByLibrary.simpleMessage(
      "Chọn vé chiều về khứ hồi",
    ),
    "chuaCoGiaVe": MessageLookupByLibrary.simpleMessage(
      "Chưa có giá vé cho chỗ này, vui lòng thử lại sau",
    ),
    "chucVu": MessageLookupByLibrary.simpleMessage("Chức vụ"),
    "close": MessageLookupByLibrary.simpleMessage("Đóng"),
    "closeAfter": MessageLookupByLibrary.simpleMessage("Đóng trang sau"),
    "coLoiKhiGiaoDich": MessageLookupByLibrary.simpleMessage(
      "Không thực hiện được giao dịch, vui lòng thử lại sau",
    ),
    "confirm": MessageLookupByLibrary.simpleMessage("Xác nhận"),
    "congTy": MessageLookupByLibrary.simpleMessage("Công ty"),
    "countdownPayment": m0,
    "country": MessageLookupByLibrary.simpleMessage("Việt Nam"),
    "currentLanguage": MessageLookupByLibrary.simpleMessage("VI"),
    "di": MessageLookupByLibrary.simpleMessage("đi"),
    "di2": m1,
    "diaChi": MessageLookupByLibrary.simpleMessage("Địa chỉ"),
    "doDaiMatKhauToiThieu": MessageLookupByLibrary.simpleMessage(
      "Mật khẩu tối thiểu 6 kí tự",
    ),
    "doiTraTheoQuyDinh": MessageLookupByLibrary.simpleMessage(
      "Đổi trả theo quy định",
    ),
    "doiTuong": MessageLookupByLibrary.simpleMessage("Đối tượng"),
    "donMuaVe": MessageLookupByLibrary.simpleMessage("Đơn mua vé"),
    "donVi": MessageLookupByLibrary.simpleMessage("Đơn vị"),
    "dongThongBao": MessageLookupByLibrary.simpleMessage("Đóng"),
    "email": MessageLookupByLibrary.simpleMessage("Email"),
    "emptyCart": MessageLookupByLibrary.simpleMessage("Giỏ vé trống"),
    "exit": MessageLookupByLibrary.simpleMessage("Thoát về trang chủ"),
    "floorT1": MessageLookupByLibrary.simpleMessage("Tầng 1"),
    "floorT2": MessageLookupByLibrary.simpleMessage("Tầng 2"),
    "floorT3": MessageLookupByLibrary.simpleMessage("Tầng 3"),
    "formatDate": MessageLookupByLibrary.simpleMessage("dd/MM/yyyy"),
    "formatShortDate": MessageLookupByLibrary.simpleMessage("dd/MM/yy"),
    "formatShortDateTime": MessageLookupByLibrary.simpleMessage("HH:mm dd/MM"),
    "friDay": MessageLookupByLibrary.simpleMessage("Thứ 6"),
    "friDayFull": MessageLookupByLibrary.simpleMessage("Thứ sáu"),
    "ga": MessageLookupByLibrary.simpleMessage("Ga"),
    "gaDen": MessageLookupByLibrary.simpleMessage("Ga đến"),
    "gaDi": MessageLookupByLibrary.simpleMessage("Ga đi"),
    "ghePhu": MessageLookupByLibrary.simpleMessage("Ghế phụ (ghế nhựa)"),
    "ghiChuSinhVien": MessageLookupByLibrary.simpleMessage(
      "Sinh viên các trường Dạy nghề, Trung học chuyên nghiệp, Cao đẳng, Đại học, Học viện (không bao gồm sau đại học). Khi đi mang theo thẻ sinh viên trùng khớp với thông tin đã điền khi mua vé",
    ),
    "ghiChuTreEm": MessageLookupByLibrary.simpleMessage(
      "Trẻ dưới 6 tuổi được miễn vé và sử dụng chung với chỗ của người lớn đi cùng (Mỗi người lớn được kèm theo tối đa 2 trẻ em miễn vé). Tuổi được tính theo ngày sinh và ngày đi tàu. Khi đi mang theo giấy khai sinh trùng khớp với thông tin đã điền khi mua vé ",
    ),
    "ghiNhoMatKhau": MessageLookupByLibrary.simpleMessage("Ghi nhớ mật khẩu"),
    "giayToNguoiMua": MessageLookupByLibrary.simpleMessage(
      "Nhập CMND/CCCD người mua vé",
    ),
    "gioDen": MessageLookupByLibrary.simpleMessage("Giờ đến"),
    "gioDi": MessageLookupByLibrary.simpleMessage("Giờ đi"),
    "gioTauGiaVe": MessageLookupByLibrary.simpleMessage("Giờ tàu giá vé"),
    "gioiTinh": MessageLookupByLibrary.simpleMessage("Giới tính"),
    "giuVeLoi": MessageLookupByLibrary.simpleMessage(
      "Không giữ được vé, vui lòng thử vé khác",
    ),
    "goodLuck": MessageLookupByLibrary.simpleMessage("Good Luck"),
    "hanhTrinh": MessageLookupByLibrary.simpleMessage("Hành trình"),
    "hayChonVeChieuDi": MessageLookupByLibrary.simpleMessage(
      "Hãy chọn vé chiều đi",
    ),
    "hayKiemTraLaiGioDenVeDi": MessageLookupByLibrary.simpleMessage(
      "Tàu đi chưa tới ga đến, thời gian kết thúc hành trình là",
    ),
    "hetHanGiuVe": MessageLookupByLibrary.simpleMessage(
      "Đã hết hạn giữ vé này, hãy bỏ vé khỏ giỏ vé",
    ),
    "hidePassword": MessageLookupByLibrary.simpleMessage("Ẩn mật khẩu"),
    "hintNhapGiayTo": MessageLookupByLibrary.simpleMessage(
      "Nhập CMND/CCCD người đi tàu *",
    ),
    "hintNhapMaVeNguoiLon": MessageLookupByLibrary.simpleMessage(
      "Trẻ em cần đi cùng với người lớn",
    ),
    "hintNhapNgaySinh": MessageLookupByLibrary.simpleMessage(
      "Ngày sinh người đi tàu",
    ),
    "hintNhapNguoiDi": MessageLookupByLibrary.simpleMessage(
      "Họ tên người đi tàu *",
    ),
    "hintNhapTheSinhVien": MessageLookupByLibrary.simpleMessage(
      "Số thẻ sinh viên người đi tàu",
    ),
    "hoTen": MessageLookupByLibrary.simpleMessage("Họ và tên"),
    "hotline": MessageLookupByLibrary.simpleMessage(
      "Số điện thoại hỗ trợ 0913006469",
    ),
    "hours": MessageLookupByLibrary.simpleMessage("giờ"),
    "khoang": MessageLookupByLibrary.simpleMessage("Khoang"),
    "khongCoInternet": MessageLookupByLibrary.simpleMessage(
      "Thiết bị không có kết nối mạng hoặc 3G-4G, vui lòng kiểm tra lại kết nối!",
    ),
    "khongSuDungKhuyenMai": MessageLookupByLibrary.simpleMessage(
      "Không sử dụng khuyến mại",
    ),
    "khongTimThayTau": MessageLookupByLibrary.simpleMessage(
      "Không tìm thấy tàu cho chuyến của bạn",
    ),
    "khongXacDinh": MessageLookupByLibrary.simpleMessage("Không xác định"),
    "khuHoi": MessageLookupByLibrary.simpleMessage("Khứ hồi"),
    "kiemTraMaxLength": MessageLookupByLibrary.simpleMessage(
      " độ dài ký tự quá lớn",
    ),
    "kioskWelcome": MessageLookupByLibrary.simpleMessage(
      "Mua vé tàu điện tử thanh toán qua thẻ, tài khoản ngân hàng tại đây",
    ),
    "language": MessageLookupByLibrary.simpleMessage("Ngôn ngữ"),
    "lastPayment": MessageLookupByLibrary.simpleMessage(
      "Vui lòng chọn chính xác phương thức thanh toán, sau lần này bạn không đổi thanh toán cho đơn này được nữa",
    ),
    "login": MessageLookupByLibrary.simpleMessage("Đăng nhập"),
    "maSoThue": MessageLookupByLibrary.simpleMessage("Mã số thuế"),
    "maSoThueKhongDungDinhDang": MessageLookupByLibrary.simpleMessage(
      "Mã số thuế không đúng định dạng",
    ),
    "minutes": MessageLookupByLibrary.simpleMessage("phút"),
    "moTaGiaVe": MessageLookupByLibrary.simpleMessage(
      "ĐVT: 1k = 1.000đ. Giá vé đã bao gồm 1000đ tiền bảo hiểm hành khách",
    ),
    "moTaNguoiCaoTuoi": MessageLookupByLibrary.simpleMessage(
      "Giảm 15% giá vé Người cao tuổi từ đủ 60 tuổi trở lên",
    ),
    "moTaSinhVien": MessageLookupByLibrary.simpleMessage(
      "Giảm 10% giá vé Sinh viên",
    ),
    "moTaTreEm": MessageLookupByLibrary.simpleMessage(
      "Giảm 25% giá vé trẻ em từ 10 tuổi trở xuống",
    ),
    "monDay": MessageLookupByLibrary.simpleMessage("Thứ 2"),
    "monDayFull": MessageLookupByLibrary.simpleMessage("Thứ hai"),
    "mua1DoanTau1HanhTrinh1Lan": MessageLookupByLibrary.simpleMessage(
      "Chỉ mua 1 đoàn tàu 1 hành trình",
    ),
    "muaToiDa10Ve": MessageLookupByLibrary.simpleMessage(
      "Mua tối đa 10 vé 1 chiều",
    ),
    "muaVeThanhCong": MessageLookupByLibrary.simpleMessage("Mua vé thành công"),
    "muaVeTheoChang": MessageLookupByLibrary.simpleMessage("Mua vé theo chặng"),
    "namKhoang4": MessageLookupByLibrary.simpleMessage("Nằm khoang 4"),
    "namKhoang6": MessageLookupByLibrary.simpleMessage("Nằm khoang 6"),
    "needExtraTime": MessageLookupByLibrary.simpleMessage(
      "Bạn có cần thêm thời gian thao tác không?",
    ),
    "next": MessageLookupByLibrary.simpleMessage("Tiếp tục"),
    "ngayDi": MessageLookupByLibrary.simpleMessage("Ngày đi"),
    "ngayDiNgayVeIncorrect": MessageLookupByLibrary.simpleMessage(
      "Ngày đi ngày về không đúng, hãy chọn lại",
    ),
    "ngaySinh": MessageLookupByLibrary.simpleMessage("Ngày sinh"),
    "ngayVe": MessageLookupByLibrary.simpleMessage("Ngày về"),
    "ngoiCung": MessageLookupByLibrary.simpleMessage("Ngồi cứng"),
    "ngoiMem": MessageLookupByLibrary.simpleMessage("Ngồi mềm"),
    "nguoiCaoTuoi": MessageLookupByLibrary.simpleMessage("Người cao tuổi"),
    "nguoiCaoTuoiHuongUuDaiTu": m2,
    "nguoiLon": MessageLookupByLibrary.simpleMessage("Người lớn"),
    "nguoiMuaHang": MessageLookupByLibrary.simpleMessage("Người mua hàng"),
    "nhapDonVi": MessageLookupByLibrary.simpleMessage("Nhập đơn vị"),
    "nhapMatKhau": MessageLookupByLibrary.simpleMessage("Nhập mật khẩu..."),
    "nhapSoDienThoai": MessageLookupByLibrary.simpleMessage(
      "Nhập số điện thoại",
    ),
    "nhapTaiKhoan": MessageLookupByLibrary.simpleMessage(" Nhập tài khoản..."),
    "nhapchucVu": MessageLookupByLibrary.simpleMessage("Nhập chức vụ"),
    "noData": MessageLookupByLibrary.simpleMessage("Không có dữ liệu"),
    "noMore": MessageLookupByLibrary.simpleMessage("~ no more ~"),
    "noteKhongXuatHoaDon": MessageLookupByLibrary.simpleMessage(
      "Khách hàng không nhập thông tin hóa đơn, Đường sắt Việt Nam sẽ xuất hóa đơn điện tử theo thông tin mua hàng ngay khi xuất vé.",
    ),
    "noteKiemTraTTHoaDon": MessageLookupByLibrary.simpleMessage(
      "Hệ thống sẽ xuất hóa đơn điện tử ngay khi xuất vé. Quý khách vui lòng kiểm tra và điền đầy đủ, chính xác mọi thông tin trên hóa đơn. Chúng tôi có quyền từ chối xử lý các yêu cầu phát sinh từ việc điều chỉnh thông tin hóa đơn của khách hàng.",
    ),
    "paymentAgain": MessageLookupByLibrary.simpleMessage(
      "Quay lại tạo thanh toán mới",
    ),
    "phienDangNhapHetHan": MessageLookupByLibrary.simpleMessage(
      "Phiên đăng nhập của bạn đã hết hạn, vui lòng đăng nhập lại!",
    ),
    "phuongThucThanhToan": MessageLookupByLibrary.simpleMessage(
      "Phương thức thanh toán",
    ),
    "satDay": MessageLookupByLibrary.simpleMessage("Thứ 7"),
    "satDayFull": MessageLookupByLibrary.simpleMessage("Thứ bảy"),
    "scanQRToGetTicket": MessageLookupByLibrary.simpleMessage(
      "Quét mã QR để tải vé về điện thoại",
    ),
    "searchGa": MessageLookupByLibrary.simpleMessage("Tìm ga"),
    "searchGaHint": MessageLookupByLibrary.simpleMessage(
      "Nhập ga hoặc tỉnh/TP",
    ),
    "selectGaDen": MessageLookupByLibrary.simpleMessage("Chọn ga đến"),
    "selectGaDi": MessageLookupByLibrary.simpleMessage("Chọn ga đi"),
    "selectNgayDi": MessageLookupByLibrary.simpleMessage("Chọn ngày đi"),
    "selectNgayVe": MessageLookupByLibrary.simpleMessage("Chọn ngày về"),
    "selected": MessageLookupByLibrary.simpleMessage("Đã chọn"),
    "settings": MessageLookupByLibrary.simpleMessage("Cài đặt"),
    "showPassword": MessageLookupByLibrary.simpleMessage("Hiển thị mật khẩu"),
    "sinhVien": MessageLookupByLibrary.simpleMessage("Sinh viên"),
    "soChoTrong": m3,
    "soDienThoai": MessageLookupByLibrary.simpleMessage("Số điện thoại *"),
    "soDienThoai1": MessageLookupByLibrary.simpleMessage("Số điện thoại"),
    "specialCharactor": MessageLookupByLibrary.simpleMessage(
      "Ёё Її Ӓӓ Ӧӧ Ӱӱ Ṳṳ",
    ),
    "sunDay": MessageLookupByLibrary.simpleMessage("Chủ nhật"),
    "sunDayFull": MessageLookupByLibrary.simpleMessage("Chủ nhật"),
    "support": MessageLookupByLibrary.simpleMessage("Trợ giúp"),
    "taikhoanDangNhap": MessageLookupByLibrary.simpleMessage(
      "Tài khoản đăng nhập",
    ),
    "tau": MessageLookupByLibrary.simpleMessage("Tàu"),
    "tauDaDi": MessageLookupByLibrary.simpleMessage("Đã đi"),
    "tenNguoiMua": MessageLookupByLibrary.simpleMessage("Tên người mua"),
    "tenNguoiMuaHoaDon": MessageLookupByLibrary.simpleMessage(
      "Tên người mua trên hóa đơn",
    ),
    "thang1": MessageLookupByLibrary.simpleMessage("Tháng 1"),
    "thang10": MessageLookupByLibrary.simpleMessage("Tháng 10"),
    "thang11": MessageLookupByLibrary.simpleMessage("Tháng 11"),
    "thang12": MessageLookupByLibrary.simpleMessage("Tháng 12"),
    "thang2": MessageLookupByLibrary.simpleMessage("Tháng 2"),
    "thang3": MessageLookupByLibrary.simpleMessage("Tháng 3"),
    "thang4": MessageLookupByLibrary.simpleMessage("Tháng 4"),
    "thang5": MessageLookupByLibrary.simpleMessage("Tháng 5"),
    "thang6": MessageLookupByLibrary.simpleMessage("Tháng 6"),
    "thang7": MessageLookupByLibrary.simpleMessage("Tháng 7"),
    "thang8": MessageLookupByLibrary.simpleMessage("Tháng 8"),
    "thang9": MessageLookupByLibrary.simpleMessage("Tháng 9"),
    "thanhTien": MessageLookupByLibrary.simpleMessage("Thành tiền"),
    "thanhToan": MessageLookupByLibrary.simpleMessage("Thanh toán"),
    "thanhToanDonMuaVe": MessageLookupByLibrary.simpleMessage(
      "Thanh toán mua vé",
    ),
    "theLenTau": MessageLookupByLibrary.simpleMessage("Thẻ lên tàu"),
    "thongBao": MessageLookupByLibrary.simpleMessage("Thông báo"),
    "thongTinCaNhan": MessageLookupByLibrary.simpleMessage("Thông tin cá nhân"),
    "thongTinHanhKhachDiTau": MessageLookupByLibrary.simpleMessage(
      "Thông tin hành khách đi tàu",
    ),
    "thongTinNguoiMua": MessageLookupByLibrary.simpleMessage(
      "Thông tin người mua",
    ),
    "thuDay": MessageLookupByLibrary.simpleMessage("Thứ 5"),
    "thuDayFull": MessageLookupByLibrary.simpleMessage("Thứ năm"),
    "thucHienThanhToanQR": MessageLookupByLibrary.simpleMessage(
      "Quét mã QR tại ứng dụng ngân hàng để thanh toán",
    ),
    "thucHienThanhToanThe": MessageLookupByLibrary.simpleMessage(
      "Quẹt thẻ tại máy POS bên cạnh để thanh toán",
    ),
    "ticket": MessageLookupByLibrary.simpleMessage("vé"),
    "ticketCart": MessageLookupByLibrary.simpleMessage("Giỏ vé"),
    "ticketInfor": MessageLookupByLibrary.simpleMessage("Thông tin vé"),
    "tienVe": MessageLookupByLibrary.simpleMessage("Tiền vé"),
    "timChuyenTau": MessageLookupByLibrary.simpleMessage("Tìm chuyến tàu"),
    "toa": MessageLookupByLibrary.simpleMessage("Toa"),
    "tongSoTien": MessageLookupByLibrary.simpleMessage("Tổng số tiền"),
    "treEm": MessageLookupByLibrary.simpleMessage("Trẻ em"),
    "treEmHuongUuDaiTu": m4,
    "tueDay": MessageLookupByLibrary.simpleMessage("Thứ 3"),
    "tueDayFull": MessageLookupByLibrary.simpleMessage("Thứ ba"),
    "ve": MessageLookupByLibrary.simpleMessage("về"),
    "veDangGiaoDich": MessageLookupByLibrary.simpleMessage(
      "Vé đã giữ bởi người khác",
    ),
    "veQuaGioBan": MessageLookupByLibrary.simpleMessage(
      "Vé đã quá giờ bán trực tuyến, vui lòng mua trực tiếp",
    ),
    "veTau": MessageLookupByLibrary.simpleMessage("VÉ TÀU"),
    "veTau0": MessageLookupByLibrary.simpleMessage(
      "BUY TRAIN BOARDING PASS HERE",
    ),
    "veTau1": MessageLookupByLibrary.simpleMessage(
      "THANH TOÁN THẺ NGÂN HÀNG, VISA/MASTER",
    ),
    "veTau2": MessageLookupByLibrary.simpleMessage("THANH TOÁN QUA QUÉT MÃ QR"),
    "veTau3": MessageLookupByLibrary.simpleMessage("NHẬN VÉ TẠI ĐÂY"),
    "veTauDSVN": MessageLookupByLibrary.simpleMessage(
      "VÉ TÀU - ĐƯỜNG SẮT VIỆT NAM",
    ),
    "veTauTetChuaBan": MessageLookupByLibrary.simpleMessage(
      "Vé tàu tết chưa mở bán",
    ),
    "version": MessageLookupByLibrary.simpleMessage("Phiên bản"),
    "viewPdfTicket": MessageLookupByLibrary.simpleMessage(
      "Xem thẻ lên tàu điện tử",
    ),
    "vuiLongChonVe": MessageLookupByLibrary.simpleMessage(
      "Vui lòng chọn vé cần mua",
    ),
    "vuiLongNhapHoaDonCongTyDiaChi": MessageLookupByLibrary.simpleMessage(
      "Hóa đơn nhập [Công ty] thì bắt buộc cần nhập [Địa chỉ]",
    ),
    "vuiLongNhapHoaDonCongTyHoacNguoiMua": MessageLookupByLibrary.simpleMessage(
      "Hóa đơn có nhập [Mã số thuế] thì bắt buộc cần nhập [Công ty] hoặc [Người mua]",
    ),
    "vuiLongNhapHoaDonMSTDiaChi": MessageLookupByLibrary.simpleMessage(
      "Hóa đơn có nhập [Mã số thuế] thì bắt buộc cần nhập [Địa chỉ]",
    ),
    "vuiLongNhapMatKhau": MessageLookupByLibrary.simpleMessage(
      "Vui lòng nhập mật khẩu",
    ),
    "vuiLongNhapSoDienThoai": MessageLookupByLibrary.simpleMessage(
      "Vui lòng nhập số điện thoại liên hệ người mua hàng",
    ),
    "vuiLongNhapTaiKhoan": MessageLookupByLibrary.simpleMessage(
      "Vui lòng nhập tài khoản",
    ),
    "vuiLongNhapThongTinHanhKhachDiTau": MessageLookupByLibrary.simpleMessage(
      "Vui lòng nhập thông tin hành khách đi tàu",
    ),
    "vuiLongTaiVe": MessageLookupByLibrary.simpleMessage(
      "Vui lòng tải vé về điện thoại của bạn",
    ),
    "wedDay": MessageLookupByLibrary.simpleMessage("Thứ 4"),
    "wedDayFull": MessageLookupByLibrary.simpleMessage("Thứ tư"),
    "xacNhanDonMuaVe": MessageLookupByLibrary.simpleMessage(
      "Xác nhận đơn mua vé",
    ),
    "xuatHoaDon": MessageLookupByLibrary.simpleMessage("Xuất hóa đơn"),
  };
}
