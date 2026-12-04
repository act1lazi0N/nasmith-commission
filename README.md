# CommissionNaSmith

Website commission minh họa của NaSmith bằng ASP.NET Web Forms, C#, .NET Framework 4.8 và SQL Server LocalDB.

[Hướng dẫn sử dụng có ảnh](docs/huong-dan-su-dung.md) · [Checklist nghiệm thu theo bảng chấm](docs/demo-acceptance.md)

## Chạy trên Windows

1. Chuẩn bị Visual Studio 2022 với workload **ASP.NET and web development**, .NET Framework 4.8 Developer Pack và IIS Express. Cài SQL Server Express LocalDB và SQL Server Command Line Utilities. Kiểm tra bằng `SqlLocalDB info` và `sqlcmd -?`.
2. Chạy [`database/nap-database.cmd`](database/nap-database.cmd). Script nạp `CommissionNaSmith` trên `(localdb)\MSSQLLocalDB` và giữ dữ liệu đã chỉnh sửa khi chạy lại. Thêm `-Demo` để nạp tài khoản, đơn và hộp thư mẫu. Khi chạy tự động, dùng `powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\database\nap-database.ps1 -Demo`.
3. Mở [`CommissionNaSmith.sln`](CommissionNaSmith.sln). Trong `NaSmith.Web`, nhấp phải `Default.aspx` và chọn **View in Browser** để mở [trang chủ](http://localhost:8088/). Từ đó vào **Bảng giá & portfolio**, hoặc **Đăng nhập** để dùng tài khoản.

Kết nối LocalDB mặc định dùng Windows Authentication qua `ConnectionStrings.example.config`. Cấu hình riêng có thể đặt trong `ConnectionStrings.config` rồi đổi `configSource` trên máy đó.

F01 dùng giá, slot và tùy chọn demo để trình diễn catalog. Các ảnh mẫu có ghi tên tác giả và giấy phép. [Nguồn ảnh F01](docs/catalog-assets.md)

## Tài khoản demo

Một database demo mới có 5 danh mục, 12 gói, 12 ảnh, 12 đánh giá mẫu, 9 đơn ở 9 trạng thái, 1 phiên bản điều khoản và 2 thư liên hệ. Khi chạy lại `-Demo`, script đặt lại vai trò, mật khẩu và số điện thoại của ba tài khoản bên dưới. Nếu số điện thoại demo thuộc tài khoản khác, script báo lỗi. Chỉ dùng tài khoản này với dữ liệu thử trên máy cục bộ.

| Email | Số điện thoại | Vai trò | Mật khẩu mặc định |
| --- | --- | --- | --- |
| `demo-khach@nasmith.test` | `0900000001` | Khách hàng | `nasmith-demo` |
| `demo-staff@nasmith.test` | `0900000002` | Nhân viên | `nasmith-demo` |
| `demo-admin@nasmith.test` | `0900000003` | Quản trị viên | `nasmith-demo` |

Dùng các hồ sơ trình duyệt riêng khi thử đồng thời các vai trò. Staff và admin vào tổng quan quản trị sau khi đăng nhập.

Giới hạn đăng nhập là 10 lượt mỗi tài khoản và 40 lượt mỗi IP trong 5 phút trên một tiến trình IIS Express. Đổi mật khẩu yêu cầu đăng nhập lại trên mọi phiên.

## Thử giỏ commission F03

Mở **Bảng giá & portfolio**, chọn một gói còn slot, chọn phụ phí và bấm **Thêm vào giỏ**. Có thể thêm cùng một gói với cấu hình khác rồi sửa, lưu hoặc xóa từng tác phẩm trong **Giỏ**. Tạm tính dùng giá hiện hành. Bấm **Đăng nhập** từ trang giỏ để quay lại giỏ đang có sau khi đăng nhập. Đăng xuất sẽ xóa giỏ của phiên.

## Thử gửi yêu cầu và theo dõi đơn F04

1. Nạp bằng `database\nap-database.cmd -Demo`. Lần nạp mới với demo có chín đơn của `demo-khach` và một phiên bản điều khoản. Sáu đơn đang xử lý giữ slot. Chạy lại giữ nguyên đơn và số slot đã dùng.
2. Đăng nhập `demo-khach@nasmith.test` và mở **Đơn của tôi**. Đơn **Cô gái giữa mùa hoa** có ba cập nhật tiến độ. Mở một đơn chờ đặt cọc hoặc chờ thanh toán để xem hướng dẫn chuyển khoản. Các thông tin ngân hàng trong `Web.config` là dữ liệu demo.
3. Thêm hai tác phẩm còn slot vào giỏ, chọn **Gửi yêu cầu**, nhập brief từ 30 ký tự, đính kèm ảnh JPEG hoặc PNG nếu cần và tích đồng ý điều khoản. Xác nhận đơn mới chứa cả hai tác phẩm, giữ đúng slot, và giỏ đã trống.
4. Trong chi tiết đơn mới, mở **Hủy đơn** rồi xác nhận. Kiểm tra trạng thái và số slot trên bảng giá. Dùng tài khoản khác để kiểm tra đường dẫn chi tiết đơn và ảnh tham chiếu trả 404.

## Thử quản trị danh mục và gói F05

1. Nạp database với `-Demo` và đăng nhập bằng tài khoản admin. Kiểm tra số liệu và các đơn gần đây trong **Tổng quan**.
2. Trong **Danh mục**, thêm một danh mục đang hoạt động. Sửa tên, sau đó kiểm tra tìm kiếm và bộ lọc trạng thái.
3. Trong **Gói commission**, bấm **Thêm gói**. Chọn danh mục vừa tạo, định dạng mô tả bằng FreeTextBox, nhập giá và slot. Thêm hai tùy chọn cùng hai ảnh có mô tả, rồi lưu. Dùng **Xem trang khách** để kiểm tra giá, mô tả, ảnh có watermark và thêm gói vào giỏ.
4. Mở gói ở hai tab. Ở tab đầu, đổi giá, ngừng bán một tùy chọn và gỡ một ảnh. Thử lưu ở tab sau để thấy thông báo xung đột. Kiểm tra giỏ đã phản ánh giá và tùy chọn hiện hành.
5. Đăng nhập bằng tài khoản staff. Thử sửa mô tả và thêm tùy chọn miễn phí. Ô giá chỉ đọc và thao tác thêm hoặc xóa gói chỉ có ở tài khoản admin.
6. Dùng admin thử xóa danh mục đang chứa gói. Sau khi xóa mềm gói, kiểm tra gói biến mất khỏi bảng giá và danh mục trống xóa được.

Ảnh portfolio quản trị nằm ở `src/NaSmith.Web/Images/portfolio/tai-len/`. Giữ thư mục này khi sao chép database sang một máy khác có dùng các ảnh tải lên. [Hướng dẫn sử dụng](docs/huong-dan-su-dung.md)

## Thử quản trị tài khoản F06

1. Nạp với `database\nap-database.cmd -Demo`, đăng nhập bằng admin rồi mở **Tài khoản**. Thử tìm theo tên, email hoặc điện thoại. Dùng bộ lọc **Đã khóa** và chuyển trang trong danh sách chưa xóa.
2. Tạo một tài khoản khách với mật khẩu ít nhất 12 ký tự. Dùng một hồ sơ trình duyệt khác để đăng nhập bằng tài khoản mới. Trong quản trị, sửa hồ sơ, đổi vai trò, khóa rồi mở khóa và đặt lại mật khẩu. Đổi vai trò, khóa hoặc đặt lại mật khẩu làm phiên cũ hết hiệu lực.
3. Xóa tài khoản thử khi không còn đơn đang mở. Mở bộ lọc **Đã xóa** để xem lại. Tài khoản khách demo có đơn đang mở nên chỉ có thể khóa. Thử đăng nhập bằng staff để kiểm tra mục **Tài khoản** chỉ có với admin.

Các tài khoản bổ sung bên dưới dùng cùng mật khẩu với bảng tài khoản demo ở trên. Chạy lại `-Demo` giữ nguyên thay đổi trên các tài khoản bổ sung.

| Họ và tên | Email | Số điện thoại | Vai trò ban đầu | Trạng thái ban đầu |
| --- | --- | --- | --- | --- |
| Nguyễn Minh Anh | `minh-anh@nasmith.test` | `0900000011` | Khách hàng | Hoạt động |
| Trần Gia Hân | `gia-han@nasmith.test` | `0900000012` | Khách hàng | Hoạt động |
| Lê Hoàng Nam | `hoang-nam@nasmith.test` | `0900000013` | Khách hàng | Hoạt động |
| Phạm Thảo Vy | `thao-vy@nasmith.test` | `0900000014` | Khách hàng | Hoạt động |
| Võ Nhật Linh | `nhat-linh@nasmith.test` | `0900000015` | Khách hàng | Hoạt động |
| Đặng Hải Yến | `hai-yen@nasmith.test` | `0900000016` | Khách hàng | Hoạt động |
| Bùi Khánh Duy | `khanh-duy@nasmith.test` | `0900000017` | Khách hàng | Hoạt động |
| Đỗ Thanh Trúc | `thanh-truc@nasmith.test` | `0900000018` | Khách hàng | Đã khóa |
| Ngô Mai Phương | `mai-phuong@nasmith.test` | `0900000019` | Nhân viên | Hoạt động |

## Thử quản trị đơn commission F07

1. Nạp với `database\nap-database.cmd -Demo`. Đăng nhập bằng staff hoặc admin rồi mở **Đơn commission**. Tìm một mã đơn hoặc lọc theo trạng thái.
2. Chọn **Tạo hộ khách**. Tìm khách theo email hoặc số điện thoại, thêm các tác phẩm đã thống nhất và xác nhận khách đã đồng ý điều khoản. Mở lại đơn bằng tài khoản khách để kiểm tra brief, tác phẩm và giá đã lưu.
3. Chuyển đơn sang **Chờ đặt cọc**. Dùng admin xác nhận đúng số tiền cọc và mã giao dịch. Đơn chuyển sang **Đang phác thảo**. Staff có thể gửi phác thảo đi duyệt và chuyển các bước xử lý tiếp theo.
4. Đăng một cập nhật tiến độ có ảnh. Kiểm tra chủ đơn thấy ảnh có watermark. Ẩn cập nhật trong trang sửa rồi kiểm tra nó biến mất khỏi dòng thời gian của khách.
5. Với đơn **Chờ thanh toán**, dùng admin xác nhận khoản còn lại trước khi đánh dấu **Đã giao**. Với một đơn khác đã hủy, chọn **Xóa** → **Xác nhận lưu trữ** rồi dùng bộ lọc **Đã lưu trữ** để xem lại.

## Thử đánh giá commission F08

1. Nạp với `database\nap-database.cmd -Demo`. Trang chủ và chi tiết gói có các mục ghi rõ **Đánh giá mẫu**.
2. Đăng nhập bằng khách demo. Từ **Đơn của tôi**, mở đơn đã giao **Phong cảnh bên hồ**, chọn **Đánh giá đơn** rồi điền tên hiển thị, số sao và nhận xét. Mỗi gói trong đơn được đánh giá một lần.
3. Dùng staff vào **Quản trị → Đánh giá**, lọc **Chờ duyệt** và chọn **Duyệt công khai**. Mở trang chủ hoặc gói của đơn để xem đánh giá, sau đó thử **Ẩn đánh giá**.
4. Dùng admin thêm hoặc sửa một nhận xét. Thử **Xóa đánh giá** và kiểm tra lại bằng bộ lọc **Đã xóa**.

## Thử bàn giao và điều khoản F09

1. Nạp với `database\nap-database.cmd -Demo`. Mở đơn **Trạm đèn cuối phố** bằng khách demo. Gửi yêu cầu sửa để trừ một lượt. Staff chuyển lại sang **Chờ duyệt phác thảo**, sau đó khách chọn **Duyệt phác thảo**.
2. Staff mở **Quản lý file bàn giao** trên đơn đang hoàn thiện và tải ảnh PNG hoặc JPEG tối đa 5 MB. Chuyển sang **Chờ thanh toán**. Sau khi admin xác nhận đủ tiền, chủ đơn có thể tải ảnh từ **File bàn giao**.
3. Admin mở **Điều khoản** để tạo, sửa, xóa bản nháp hoặc xác nhận áp dụng. Mở một đơn cũ để kiểm tra đường dẫn tới phiên bản đã đồng ý.
4. Gửi thư ở trang **Liên hệ**. Dùng admin mở **Quản trị → Liên hệ** để đọc và đánh dấu đã đọc.

## Kiểm tra trước khi phát hành

1. Dùng [checklist nghiệm thu](docs/demo-acceptance.md) để đối chiếu từng dòng bảng chấm trên bản mã nguồn cần phát hành.
2. Kiểm tra **main-no-plans** trên PR hoặc push vào `main` và `release/*`, cũng như tag `v*` hoặc `release/*`. Điều kiện là cây Git phát hành không chứa file plan, log hoặc cache. Xem [workflow phát hành](.github/workflows/main-no-plans.yml).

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

SqlDataAccess 1.0.0.0 và FreeTextBox 3.1.6 đi kèm bộ bài mẫu LTWEB. [Phiên bản và cách dùng](lib/README.md)
