# Hướng dẫn dùng bản demo CommissionNaSmith

## Mở website

1. Trên Windows, cài Visual Studio 2022 với **ASP.NET and web development**, .NET Framework 4.8 Developer Pack, IIS Express và SQL Server Express LocalDB. Trong PowerShell, thử `SqlLocalDB info` và `sqlcmd -?` để kiểm tra hai công cụ database.
2. Tải và giải nén dự án. Từ thư mục dự án, chạy `database\nap-database.cmd -Demo`. Dòng cuối báo **Đã nạp database CommissionNaSmith**. Nếu thiếu `sqlcmd` hoặc LocalDB, kiểm tra cài đặt và mở cửa sổ PowerShell mới trước khi thử lại.
3. Mở `CommissionNaSmith.sln`. Nhấp phải `Default.aspx` ở gốc website và chọn **View in Browser**. Trình duyệt mở [trang chủ NaSmith](http://localhost:8088/). Nếu cổng 8088 đang bận, đóng phiên IIS Express cũ của dự án rồi thử lại.

## Đăng nhập

Chọn **Đăng nhập**, rồi nhập email hoặc số điện thoại và mật khẩu trong bảng. Chỉ dùng các tài khoản này với bản demo trên máy cục bộ.

| Email | Số điện thoại | Vai trò | Mật khẩu |
| --- | --- | --- | --- |
| demo-khach@nasmith.test | 0900000001 | Khách hàng | `nasmith-demo` |
| demo-staff@nasmith.test | 0900000002 | Nhân viên | `nasmith-demo` |
| demo-admin@nasmith.test | 0900000003 | Quản trị viên | `nasmith-demo` |

Nếu quên mật khẩu demo, chạy lại `database\nap-database.cmd -Demo`. Nếu số điện thoại demo đã thuộc tài khoản khác, bản nạp sẽ báo lỗi.

## Xem phía khách

1. Mở **Bảng giá & portfolio**, chọn một gói còn slot và thử thêm tùy chọn vào **Giỏ**.
2. Bấm **Gửi yêu cầu**. Nhập brief, đọc và đồng ý điều khoản. Có thể đính kèm tối đa 5 ảnh tham chiếu JPEG hoặc PNG, mỗi ảnh tối đa 5 MB.
3. Mở **Đơn của tôi**, chọn một đơn mẫu và xem thanh bước cùng dòng thời gian.

## Quản trị danh mục và gói

1. Đăng nhập bằng admin. Trang **Tổng quan** hiển thị tình hình slot và các đơn mới nhất.
2. Chọn **Danh mục** → **Thêm danh mục**. Nhập tên, giữ **Hoạt động** và bấm **Lưu danh mục**. Có thể để trống mã để tạo từ tên. Danh sách có nút **Sửa** và **Xóa**. Muốn xóa danh mục đang chứa gói, hãy chuyển hoặc xóa các gói trước.
3. Chọn **Gói commission** → **Thêm gói**. Chọn danh mục. Nhập tên, tóm tắt, giá và slot. Dùng thanh công cụ ở ô **Mô tả** để định dạng chữ và thêm danh sách.
4. Bấm **Thêm dòng tùy chọn** để thêm phụ phí, hoặc đặt **Ngừng bán** cho một tùy chọn cũ. Mở **Tải thêm ảnh** và chọn ảnh JPEG hoặc PNG. Nhập mô tả cho mỗi ảnh, sắp thứ tự và giữ tối đa 6 ảnh cho gói.
5. Bấm **Lưu gói**. Trong danh sách gói, chọn **Xem trang khách** để xem mô tả, ảnh và giá. Chọn **Sửa** để cập nhật hoặc **Xóa** để ẩn gói khỏi bảng giá. Đơn cũ giữ giá đã ghi khi khách gửi yêu cầu.
6. Thử đăng nhập bằng tài khoản staff. Nhân viên quản lý danh mục và chỉnh sửa nội dung, slot, ảnh và tùy chọn của gói. Quản trị viên có quyền thêm hoặc xóa gói và đổi giá.

Ảnh portfolio tải lên nằm ở `src/NaSmith.Web/Images/portfolio/tai-len/`. Ảnh tham chiếu của đơn nằm trong `src/NaSmith.Web/App_Data/Uploads/`.

## Quản trị tài khoản

1. Đăng nhập bằng admin và chọn **Tài khoản** ở thanh điều hướng quản trị. Tìm theo họ tên, email hoặc điện thoại. Có thể lọc theo vai trò hoặc trạng thái, sắp xếp danh sách và xem 10 tài khoản mỗi trang. [Danh sách tài khoản mẫu](../README.md#thử-quản-trị-tài-khoản-f06)
2. Chọn **Thêm tài khoản**. Nhập họ tên, email, điện thoại, vai trò và mật khẩu ban đầu từ 12 đến 128 ký tự, rồi nhập lại mật khẩu để xác nhận. Email và số điện thoại phải khác các tài khoản đã có, kể cả tài khoản đã xóa.
3. Chọn **Sửa** để cập nhật hồ sơ hoặc vai trò. Để thay đổi trạng thái, chọn **Khóa** hoặc **Mở khóa** rồi xác nhận. Khóa tài khoản kết thúc các phiên hiện tại và ngăn đăng nhập. Mở khóa cho phép đăng nhập lại bằng mật khẩu hiện tại.
4. Trong trang sửa, nhập mật khẩu mới hai lần rồi chọn **Đặt lại mật khẩu**. Các phiên cũ hết hiệu lực và người dùng cần dùng mật khẩu mới.
5. Chọn **Xóa** rồi xác nhận. Tài khoản chuyển sang bộ lọc **Đã xóa** và lịch sử đơn vẫn được giữ. Nếu tài khoản còn đơn đang mở, trang sửa cho biết số đơn và cho phép khóa thay thế.
6. Bạn có thể cập nhật hồ sơ của chính mình, còn vai trò và trạng thái của bạn được hệ thống bảo vệ. Hệ thống luôn giữ ít nhất một quản trị viên đang hoạt động.

## Quản trị đơn commission

1. Staff và admin mở **Đơn commission** để tìm theo mã, tiêu đề, tên, email hoặc số điện thoại của khách. Bộ lọc hỗ trợ trạng thái và đơn đã lưu trữ.
2. Để tạo hộ, tìm tài khoản của khách, chọn gói và thêm từng tác phẩm cùng tùy chọn. Kiểm tra tổng tiền và cọc, nhập yêu cầu và xác nhận khách đã đồng ý điều khoản. Khách thấy đơn ở **Đơn của tôi**.
3. Mở **Sửa** để xử lý đơn. Admin đối chiếu giao dịch ngân hàng và nhập số tiền thực nhận cùng mã giao dịch. Xác nhận cọc chuyển đơn sang **Đang phác thảo**. Sau khi nhận đủ tiền và thực sự gửi tranh, cập nhật trạng thái **Đã giao**.
4. Chọn **Đăng cập nhật** để gửi ghi chú cho khách. Có thể kèm một ảnh JPEG hoặc PNG tối đa 5 MB. Trong **Sửa cập nhật**, bỏ chọn **Hiển thị cho khách trong dòng thời gian** để ẩn bài và ảnh. Ảnh riêng tư được lưu tại `src/NaSmith.Web/App_Data/Uploads/tien-do/`.
5. Để dọn một đơn đã hủy, chọn **Xóa** và xác nhận lưu trữ. Đơn vẫn còn trong bộ lọc **Đã lưu trữ**.

## Đánh giá commission

1. Khách mở đơn **Đã giao** và chọn **Đánh giá đơn**. Chọn gói, điền tên hiển thị, chấm từ 1 đến 5 sao và viết nhận xét. Mỗi gói trong đơn được đánh giá một lần. Tên và nhận xét xuất hiện công khai sau khi bài được duyệt.
2. Staff và admin mở **Quản trị → Đánh giá** để xem hàng chờ. **Duyệt công khai** đưa bài lên trang chủ và chi tiết gói. **Ẩn đánh giá** gỡ bài khỏi hai nơi đó.
3. Admin có thể nhập phản hồi khách đã đồng ý cho đăng, sửa nội dung đánh giá và xóa mềm. Xem các bài đã xóa bằng bộ lọc **Đã xóa**.

## Phác thảo, bàn giao và liên hệ

1. Khi đơn **Chờ duyệt phác thảo**, khách xem dòng thời gian, chọn **Duyệt phác thảo** hoặc nhập nội dung rồi chọn **Yêu cầu sửa**. Mỗi yêu cầu sử dụng một lượt sửa. Phản hồi xuất hiện trong lịch sử đơn.
2. Từ bước **Đang hoàn thiện**, staff hoặc admin quản lý tối đa 6 ảnh bàn giao PNG hoặc JPEG, tối đa 5 MB mỗi file. File đã chuẩn hóa được lưu trong `src/NaSmith.Web/App_Data/Uploads/ban-giao/`. Khách tải được khi đơn đến bước thanh toán và đã xác nhận đủ tiền.
3. Admin dùng **Điều khoản** để biên tập bản nháp. Khi áp dụng một bản mới, bản trước được lưu trữ và đơn cũ giữ nguyên phiên bản điều khoản.
4. Người xem gửi thư qua **Liên hệ** ở chân trang. Admin mở **Quản trị → Liên hệ** để đọc thông tin người gửi và đánh dấu đã đọc.
