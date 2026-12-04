# Hướng dẫn dùng bản demo CommissionNaSmith

Chọn một luồng để bắt đầu. [Mở website](#mở-website) · [Đặt commission](#đặt-commission) · [Quản trị đơn](#quản-trị-đơn-commission) · [Xử lý sự cố](#xử-lý-sự-cố)

## Mở website

1. Trên Windows, mở Visual Studio Installer. Chọn workload **ASP.NET and web development**, **IIS Express** và **.NET Framework 4.8 Developer Pack**. Cài SQL Server Express LocalDB và bản `sqlcmd` dùng ODBC. Kiểm tra rằng PowerShell chạy được `SqlLocalDB info` và `sqlcmd -?`. [Developer Pack 4.8](https://learn.microsoft.com/dotnet/framework/install/guide-for-developers) · [LocalDB](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/sql-server-express-localdb) · [Cài sqlcmd](https://learn.microsoft.com/en-us/sql/tools/sqlcmd/sqlcmd-download-install)
2. Clone repo hoặc tải ZIP qua **Code → Download ZIP**, sau đó giải nén vào một thư mục dễ tìm. DLL đã có trong `Bin`. [Phiên bản thư viện](../lib/README.md)
3. Mở PowerShell tại thư mục gốc của dự án và chạy `database\nap-database.cmd -Demo`. Chờ dòng **Đã nạp database CommissionNaSmith**, sau đó nhấn phím bất kỳ để đóng thông báo. Lần nạp mới có 5 danh mục, 12 gói, 12 ảnh, 9 đơn, 1 phiên bản điều khoản, 12 đánh giá mẫu và 2 thư liên hệ.
4. Mở `CommissionNaSmith.sln`. Nhấp phải `Default.aspx` dưới **NaSmith.Web** và chọn **View in Browser**. [Trang chủ NaSmith](http://localhost:8088/)

![Trang chủ với lối vào đặt commission và bảng giá](huong-dan/anh/trang-chu.png)

## Đăng nhập

Chọn **Đăng nhập**, rồi nhập email hoặc số điện thoại và mật khẩu trong bảng. Chỉ dùng các tài khoản này với bản demo trên máy cục bộ.

![Biểu mẫu đăng nhập](huong-dan/anh/dang-nhap.png)

| Email | Số điện thoại | Vai trò | Mật khẩu |
| --- | --- | --- | --- |
| demo-khach@nasmith.test | 0900000001 | Khách hàng | `nasmith-demo` |
| demo-staff@nasmith.test | 0900000002 | Nhân viên | `nasmith-demo` |
| demo-admin@nasmith.test | 0900000003 | Quản trị viên | `nasmith-demo` |

Nếu quên mật khẩu demo, chạy lại `database\nap-database.cmd -Demo`. Nếu số điện thoại demo đã thuộc tài khoản khác, bản nạp sẽ báo lỗi.

Staff và admin vào **Tổng quan** sau khi đăng nhập. Khách dùng **Đơn của tôi** để xem đơn. Mở các hồ sơ trình duyệt riêng khi cần dùng nhiều vai trò cùng lúc.

## Tìm gói và sửa giỏ

1. Mở **Bảng giá & portfolio**. Nhập tên gói hoặc chọn danh mục và khoảng giá. Chọn thứ tự sắp xếp rồi bấm **Áp dụng**. Dùng nút **Trang sau** để xem tiếp hoặc **Xóa bộ lọc** để trở về danh sách đầy đủ.
2. Mở một gói để xem tranh, giá, slot, phụ phí và đánh giá. Chọn các tùy chọn rồi bấm **Thêm vào giỏ**. Nếu hết slot, chọn gói khác hoặc thử lại khi có chỗ.

![Bảng giá với bộ lọc danh mục, giá và các gói commission](huong-dan/anh/bang-gia.png)

3. Trong **Giỏ**, đổi số lượng tùy chọn rồi bấm **Lưu tùy chọn**. Đọc tạm tính sau mỗi thay đổi. Bấm **Xóa** ở dòng cần bỏ. Nếu hệ thống yêu cầu đăng nhập, đăng nhập từ giỏ để quay lại các tác phẩm đã chọn.

![Giỏ commission với tùy chọn từng tác phẩm và tạm tính](huong-dan/anh/gio.png)

## Đặt commission

1. Từ giỏ, bấm **Gửi yêu cầu**. Nhập tiêu đề, brief từ 30 ký tự và hạn mong muốn nếu có. Có thể đính kèm tối đa 5 ảnh JPEG hoặc PNG, mỗi ảnh tối đa 5 MB.
2. Kiểm tra tạm tính, đọc và đồng ý điều khoản rồi gửi. Lưu mã đơn ở màn hình xác nhận. Nếu giá hoặc slot vừa đổi, kiểm tra lại giỏ trước khi gửi lại.

![Biểu mẫu gửi yêu cầu và tóm tắt giá](huong-dan/anh/dat-commission.png)

3. Mở **Đơn của tôi**, chọn một mã đơn và xem thanh bước, dòng thời gian, tiến độ và thanh toán. Khi chờ chuyển khoản, dùng đúng số tiền và nội dung hiện trên đơn. Thông tin ngân hàng của bản demo chỉ dùng để trình diễn.
4. Với đơn chưa cọc đang chờ xác nhận hoặc chờ đặt cọc, mở **Hủy đơn** và xác nhận. Đơn chuyển sang **Đã hủy** và slot được trả.

![Thanh trạng thái đơn và dòng thời gian tiến độ](huong-dan/anh/theo-doi-don.png)

## Quản trị danh mục và gói

1. Đăng nhập bằng admin. Trang **Tổng quan** hiển thị tình hình slot và các đơn mới nhất.
2. Chọn **Danh mục** → **Thêm danh mục**. Nhập tên, giữ **Hoạt động** và bấm **Lưu danh mục**. Có thể để trống mã để tạo từ tên. Danh sách có nút **Sửa** và **Xóa**. Muốn xóa danh mục đang chứa gói, hãy chuyển hoặc xóa các gói trước.
3. Chọn **Gói commission** → **Thêm gói**. Chọn danh mục. Nhập tên, tóm tắt, giá và slot. Dùng thanh công cụ ở ô **Mô tả** để định dạng chữ và thêm danh sách.
4. Bấm **Thêm dòng tùy chọn** để thêm phụ phí, hoặc đặt **Ngừng bán** cho một tùy chọn cũ. Mở **Tải thêm ảnh** và chọn ảnh JPEG hoặc PNG. Nhập mô tả cho mỗi ảnh, sắp thứ tự và giữ tối đa 6 ảnh cho gói.
5. Bấm **Lưu gói**. Trong danh sách gói, chọn **Xem trang khách** để xem mô tả, ảnh và giá. Chọn **Sửa** để cập nhật hoặc **Xóa** để ẩn gói khỏi bảng giá. Đơn cũ giữ giá đã ghi khi khách gửi yêu cầu.
6. Thử đăng nhập bằng tài khoản staff. Nhân viên quản lý danh mục và chỉnh sửa nội dung, slot, ảnh và tùy chọn của gói. Quản trị viên có quyền thêm hoặc xóa gói và đổi giá.

![Tổng quan quản trị và các đơn mới nhất](huong-dan/anh/quan-tri.png)

![Bảng gói commission trong quản trị](huong-dan/anh/quan-tri-goi.png)

Ảnh portfolio tải lên nằm ở `src/NaSmith.Web/Images/portfolio/tai-len/`. Ảnh tham chiếu của đơn nằm trong `src/NaSmith.Web/App_Data/Uploads/`.

## Quản trị tài khoản

1. Đăng nhập bằng admin và chọn **Tài khoản** ở thanh điều hướng quản trị. Tìm theo họ tên, email hoặc điện thoại. Có thể lọc theo vai trò hoặc trạng thái, sắp xếp danh sách và xem 10 tài khoản mỗi trang. [Danh sách tài khoản mẫu](../README.md#thử-quản-trị-tài-khoản-f06)
2. Chọn **Thêm tài khoản**. Nhập họ tên, email, điện thoại, vai trò và mật khẩu ban đầu từ 12 đến 128 ký tự, rồi nhập lại mật khẩu để xác nhận. Email và số điện thoại phải khác các tài khoản đã có, kể cả tài khoản đã xóa.
3. Chọn **Sửa** để cập nhật hồ sơ hoặc vai trò. Để thay đổi trạng thái, chọn **Khóa** hoặc **Mở khóa** rồi xác nhận. Khóa tài khoản kết thúc các phiên hiện tại và ngăn đăng nhập. Mở khóa cho phép đăng nhập lại bằng mật khẩu hiện tại.
4. Trong trang sửa, nhập mật khẩu mới hai lần rồi chọn **Đặt lại mật khẩu**. Các phiên cũ hết hiệu lực và người dùng cần dùng mật khẩu mới.
5. Chọn **Xóa** rồi xác nhận. Tài khoản chuyển sang bộ lọc **Đã xóa** và lịch sử đơn vẫn được giữ. Nếu tài khoản còn đơn đang mở, trang sửa cho biết số đơn và cho phép khóa thay thế.
6. Bạn có thể cập nhật hồ sơ của chính mình, còn vai trò và trạng thái của bạn được hệ thống bảo vệ. Hệ thống luôn giữ ít nhất một quản trị viên đang hoạt động.

![Danh sách tài khoản demo và bộ lọc](huong-dan/anh/tai-khoan.png)

## Quản trị đơn commission

1. Staff và admin mở **Đơn commission** để tìm theo mã, tiêu đề, tên, email hoặc số điện thoại của khách. Bộ lọc hỗ trợ trạng thái và đơn đã lưu trữ.
2. Để tạo hộ, tìm tài khoản của khách, chọn gói và thêm từng tác phẩm cùng tùy chọn. Kiểm tra tổng tiền và cọc, nhập yêu cầu và xác nhận khách đã đồng ý điều khoản. Khách thấy đơn ở **Đơn của tôi**.
3. Mở **Sửa** để xử lý đơn. Admin đối chiếu giao dịch ngân hàng và nhập số tiền thực nhận cùng mã giao dịch. Xác nhận cọc chuyển đơn sang **Đang phác thảo**. Sau khi nhận đủ tiền và thực sự gửi tranh, cập nhật trạng thái **Đã giao**.
4. Chọn **Đăng cập nhật** để gửi ghi chú cho khách. Có thể kèm một ảnh JPEG hoặc PNG tối đa 5 MB. Trong **Sửa cập nhật**, bỏ chọn **Hiển thị cho khách trong dòng thời gian** để ẩn bài và ảnh. Ảnh riêng tư được lưu tại `src/NaSmith.Web/App_Data/Uploads/tien-do/`.
5. Để dọn một đơn đã hủy, chọn **Xóa** và xác nhận lưu trữ. Đơn vẫn còn trong bộ lọc **Đã lưu trữ**.

![Danh sách đơn theo từng trạng thái](huong-dan/anh/quan-tri-don.png)

## Đánh giá commission

1. Khách mở đơn **Đã giao** và chọn **Đánh giá đơn**. Chọn gói, điền tên hiển thị, chấm từ 1 đến 5 sao và viết nhận xét. Mỗi gói trong đơn được đánh giá một lần. Tên và nhận xét xuất hiện công khai sau khi bài được duyệt.
2. Staff và admin mở **Quản trị → Đánh giá** để xem hàng chờ. **Duyệt công khai** đưa bài lên trang chủ và chi tiết gói. **Ẩn đánh giá** gỡ bài khỏi hai nơi đó.
3. Admin có thể nhập phản hồi khách đã đồng ý cho đăng, sửa nội dung đánh giá và xóa mềm. Xem các bài đã xóa bằng bộ lọc **Đã xóa**.

![Danh sách quản trị đánh giá](huong-dan/anh/quan-tri-danh-gia.png)

## Phác thảo, bàn giao và liên hệ

1. Khi đơn **Chờ duyệt phác thảo**, khách xem dòng thời gian, chọn **Duyệt phác thảo** hoặc nhập nội dung rồi chọn **Yêu cầu sửa**. Mỗi yêu cầu sử dụng một lượt sửa. Phản hồi xuất hiện trong lịch sử đơn.
2. Từ bước **Đang hoàn thiện**, staff hoặc admin quản lý tối đa 6 ảnh bàn giao PNG hoặc JPEG, tối đa 5 MB mỗi file. File đã chuẩn hóa được lưu trong `src/NaSmith.Web/App_Data/Uploads/ban-giao/`. Khách tải được khi đơn đến bước thanh toán và đã xác nhận đủ tiền.
3. Admin dùng **Điều khoản** để biên tập bản nháp. Khi áp dụng một bản mới, bản trước được lưu trữ và đơn cũ giữ nguyên phiên bản điều khoản.
4. Người xem gửi thư qua **Liên hệ** ở chân trang. Admin mở **Quản trị → Liên hệ** để đọc thông tin người gửi và đánh dấu đã đọc.

![Tạo hoặc sửa bản nháp từ danh sách điều khoản](huong-dan/anh/quan-tri-dieu-khoan.png)

![Hộp thư với thư đã đọc và chưa đọc](huong-dan/anh/hop-thu.png)

## Xử lý sự cố

| Hiện tượng | Cách xử lý |
| --- | --- |
| PowerShell báo không tìm thấy `SqlLocalDB.exe` hoặc `sqlcmd.exe` | Cài thành phần còn thiếu ở mục **Mở website**, mở cửa sổ PowerShell mới và kiểm tra lại hai lệnh. |
| LocalDB không khởi động | Mở PowerShell bằng tài khoản Windows dùng để mở Visual Studio. Chạy `SqlLocalDB info MSSQLLocalDB` rồi `SqlLocalDB start MSSQLLocalDB`. Nếu vẫn lỗi, xem thông báo của LocalDB và kiểm tra tên instance trong cấu hình trước khi nạp lại. |
| Visual Studio yêu cầu target 4.8 | Cài **.NET Framework 4.8 Developer Pack**. |
| Cổng 8088 đang bận | Dừng bản NaSmith cũ trong Visual Studio hoặc IIS Express rồi mở lại `Default.aspx`. |
| Quên mật khẩu demo | Chạy lại `database\nap-database.cmd -Demo` để đặt lại mật khẩu cho ba tài khoản demo chính. |
| Cần làm lại bài demo từ đầu | Dùng database thử riêng. Sao lưu database và thư mục ảnh trước khi xóa dữ liệu trong bản thử. Nạp lại `-Demo` giữ các đơn đã có. |
| Ảnh tải lên bị mất khi chuyển sang máy khác | Sao chép database cùng `src/NaSmith.Web/App_Data/Uploads/` và `src/NaSmith.Web/Images/portfolio/tai-len/`. Các ảnh tải lên nằm ngoài Git. |

## Đối chiếu bảng chấm

| Nhóm | Trang dùng để trình diễn |
| --- | --- |
| Giao diện khách · 4 điểm | Trang chủ, bảng giá, chi tiết gói, giỏ, gửi yêu cầu và đơn của tôi. |
| Quản trị · 6 điểm | Đăng nhập, phân quyền, danh mục, gói commission, tài khoản, đơn commission, đánh giá và bố cục quản trị. |
| Phần mở rộng | Duyệt phác thảo, file bàn giao, điều khoản và liên hệ. |

[Kịch bản nghiệm thu theo từng dòng bảng điểm](demo-acceptance.md)
