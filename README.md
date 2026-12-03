# CommissionNaSmith

Website commission minh họa của NaSmith bằng ASP.NET Web Forms, C#, .NET Framework 4.8 và SQL Server LocalDB.

## Chạy trên Windows

1. Chuẩn bị Visual Studio với workload **ASP.NET and web development**, .NET Framework 4.8 Developer Pack và IIS Express. Đảm bảo `SqlLocalDB.exe` và `sqlcmd.exe` có trong `PATH`.
2. Chạy [`database/nap-database.cmd`](database/nap-database.cmd). Script nạp `CommissionNaSmith` trên `(localdb)\MSSQLLocalDB` và giữ dữ liệu đã chỉnh sửa khi chạy lại. Lần nạp mới có 5 danh mục, 12 gói và 12 ảnh. Khi chạy tự động, gọi `powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\database\nap-database.ps1`.
3. Mở [`CommissionNaSmith.sln`](CommissionNaSmith.sln). Trong `NaSmith.Web`, nhấp phải `Default.aspx` và chọn **View in Browser** để mở [trang chủ](http://localhost:8088/). Từ đó vào **Bảng giá & portfolio**, hoặc **Đăng nhập** để dùng tài khoản.

Kết nối LocalDB mặc định dùng Windows Authentication qua `ConnectionStrings.example.config`. Cấu hình riêng có thể đặt trong `ConnectionStrings.config` rồi đổi `configSource` trên máy đó.

F01 dùng giá, slot và tùy chọn demo để trình diễn catalog. Các ảnh mẫu có ghi tên tác giả và giấy phép. [Nguồn ảnh F01](docs/catalog-assets.md)

## Tài khoản demo F02

1. Mở `/DangKy.aspx` và đăng ký `demo-khach@nasmith.test`, `demo-staff@nasmith.test` và `demo-admin@nasmith.test`. Mỗi tài khoản dùng một số điện thoại riêng và mật khẩu do bạn đặt, từ 12 đến 128 ký tự.
2. Chạy `database\nap-database.cmd -Demo` trên LocalDB của dự án. Script cấp đúng vai trò cho ba tài khoản đã đăng ký và giữ nguyên mật khẩu. Nếu đã đăng nhập trước khi được cấp vai trò, hãy đăng nhập lại.
3. Dùng các hồ sơ trình duyệt riêng để thử đồng thời. Khách vào hồ sơ sau đăng nhập. Staff và admin vào tổng quan quản trị. `/Admin/TaiKhoan.aspx` và `/Admin/TaiKhoanSua.aspx` dành cho admin, giao diện quản lý tài khoản nằm ở F06.

Giới hạn đăng nhập là 10 lượt mỗi tài khoản và 40 lượt mỗi IP trong 5 phút trên một tiến trình IIS Express. Đổi mật khẩu yêu cầu đăng nhập lại trên mọi phiên.

## Thử giỏ commission F03

Mở **Bảng giá & portfolio**, chọn một gói còn slot, chọn phụ phí và bấm **Thêm vào giỏ**. Có thể thêm cùng một gói với cấu hình khác rồi sửa, lưu hoặc xóa từng tác phẩm trong **Giỏ**. Tạm tính dùng giá hiện hành. Bấm **Đăng nhập** từ trang giỏ để quay lại giỏ đang có sau khi đăng nhập. Đăng xuất sẽ xóa giỏ của phiên.

## Phụ thuộc đi kèm

Website nạp DLL trực tiếp từ `src/NaSmith.Web/Bin`. Các phiên bản gói và assembly lần lượt như sau.

| DLL | Gói NuGet | Assembly |
| --- | --- | --- |
| `BCrypt-Net-Next.dll` | 4.2.0 | 4.2.0.0 |
| `System.Buffers.dll` | 4.6.1 | 4.0.5.0 |
| `System.Memory.dll` | 4.6.3 | 4.0.5.0 |
| `System.Numerics.Vectors.dll` | 4.6.1 | 4.1.6.0 |
| `System.Runtime.CompilerServices.Unsafe.dll` | 6.1.2 | 6.0.3.0 |

Giấy phép đi cùng các thư viện. [BCrypt](src/NaSmith.Web/Bin/LICENSE.BCrypt.Net-Next.txt) · [.NET](src/NaSmith.Web/Bin/LICENSE.DotNet.txt) · [jQuery 3.7.1](src/NaSmith.Web/Scripts/vendor/LICENSE.jquery.txt)
