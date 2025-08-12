# Hệ thống PAOCOFFEE - Quản lý quán cà phê

## Giới thiệu
Đây là hệ thống quản lý quán cà phê gồm:
- Website cho khách hàng
- App Flutter cho nhân viên/quản lý
- Backend: ASP.NET Core
- CSDL: SQL Server

## Cấu trúc project
- `ClientWeb`: Website khách hàng (HTML, CSS, JS)
- `StaffApp`: Ứng dụng Flutter cho nhân viên
- `BackendAPI`: ASP.NET Core Web API
- `Database`: Scripts tạo database SQL Server

## Trình tự triển khai
- Kết nối Database vào IDE đang chạy project 
- Build backend bằng lệnh run --project PaoCoffee.Api 
- Mở web (các file .html) local bằng Live Server
- Mở app (file main.dart) bằng máy ảo Android Studio 

## Trình tự tương tác giữa các thành phần:
- Đăng nhập app bằng số điện thoại: 0123456789 - mật khẩu là ký tự bất kỳ
- Đặt đơn trên Website (thêm vào giỏ hàng, xác nhận đặt hàng)
- Cập nhật trạng thái đơn hàng trên App
- Bấm thanh toán đơn hàng trên website khi đơn hàng ở trạng thái Nhân viên phục vụ đơn (trang Theo dõi đơn hàng)
- Xác nhận phương thức thanh toán đơn trên website (trang Thanh toán đơn hàng)
- Tiếp nhận khách hàng thanh toán và Xác nhận hoàn thành đơn hàng trên App
- Đơn hàng hoàn thành được lưu vào DB, theo dõi thống kê trên App

