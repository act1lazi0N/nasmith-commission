# Nghiệm thu CommissionNaSmith

## Chuẩn bị buổi demo

1. Mở bản mã nguồn cần nghiệm thu trên Windows. Chạy `database\nap-database.cmd`, sau đó chạy `database\nap-database.cmd -Demo` hai lần. Trên database mới, lần nạp demo cho 5 danh mục, 12 gói, 12 ảnh, 9 đơn ở 9 trạng thái, 1 phiên bản điều khoản, 12 đánh giá mẫu và 2 thư liên hệ mẫu. Lần nạp lại giữ số đơn, số slot đang dùng và nội dung đã chỉnh sửa.
2. Mở `CommissionNaSmith.sln` trong Visual Studio, chọn **View in Browser** từ `Default.aspx` và kiểm tra [trang chủ](http://localhost:8088/). DLL đã có trong `Bin`.
3. Dùng hồ sơ trình duyệt riêng cho khách, staff và admin. Chuẩn bị một ảnh JPEG hoặc PNG tối đa 5 MB, đặt tên dễ nhận biết. Dùng tệp và nội dung giả lập khi trình diễn thanh toán.
4. Ghi commit, ngày kiểm tra và kết quả vào bản sao của checklist này. Cột điểm ghi theo tiêu chí trình diễn, để người chấm ghi kết quả thực tế.

[Cách chạy và tài khoản demo](huong-dan-su-dung.md#mở-website)

## Giao diện khách · 4,00 điểm

| Đã kiểm | Hạng mục | Điểm | Thao tác và kết quả cần thấy |
| --- | --- | ---: | --- |
| ☐ | Trang chủ | 1,00 | Mở trang chủ khi chưa đăng nhập. Kiểm tra banner, nút đặt commission, ảnh portfolio mới, danh mục, gói nổi bật và đánh giá mẫu có nhãn. Bấm một ảnh để mở đúng gói. Kiểm tra liên kết ghi công ảnh. |
| ☐ | Bảng giá và danh mục | 0,75 | Tìm theo tên gói, lọc danh mục và khoảng giá. Chọn giá tăng dần rồi đối chiếu các thẻ. Bỏ lọc, chuyển trang. Tìm một chuỗi không có kết quả để thấy trạng thái rỗng. |
| ☐ | Chi tiết gói | 0,75 | Mở **Chân dung cổ điển**. Kiểm tra ảnh, mô tả, giá, slot, tùy chọn có số lượng và đánh giá. Mở điều khoản từ trang gói. Khi gói hết slot, nút thêm vào giỏ biến mất. |
| ☐ | Giỏ commission | 0,75 | Thêm hai tác phẩm, đổi tùy chọn trên một dòng và lưu. Đối chiếu tạm tính. Bỏ một dòng rồi kiểm tra số lượng và tổng tiền. Đăng nhập từ giỏ và kiểm tra giỏ còn nguyên. |
| ☐ | Gửi yêu cầu và theo dõi đơn | 0,75 | Từ giỏ, nhập brief và ảnh tham chiếu. Thử bỏ chọn điều khoản để thấy gửi bị chặn. Đồng ý rồi gửi, kiểm tra giỏ trống và đơn xuất hiện trong **Đơn của tôi**. Mở **Cô gái giữa mùa hoa** để xem thanh bước và ba cập nhật tiến độ. Hủy một đơn mới chưa cọc rồi kiểm tra slot được trả. |

## Quản trị · 6,00 điểm

| Đã kiểm | Hạng mục | Điểm | Thao tác và kết quả cần thấy |
| --- | --- | ---: | --- |
| ☐ | Đăng nhập | 0,50 | Staff và admin đăng nhập ở hai hồ sơ trình duyệt và vào **Tổng quan**. Kiểm tra số slot và danh sách đơn mới. |
| ☐ | Phân quyền | 0,25 | Khách mở `/Admin/Don.aspx` nhận 403. Staff mở `/Admin/TaiKhoan.aspx` nhận 403. Staff mở trang sửa gói thấy giá chỉ đọc, còn admin đổi được giá. |
| ☐ | Danh mục | 1,00 | **Danh sách:** tìm mẫu. **Thêm:** tạo một danh mục đang hoạt động. **Sửa:** đổi tên và lọc lại. **Xóa:** xác nhận xóa danh mục sau khi đã gỡ các gói phụ thuộc. Mỗi thao tác 0,25. |
| ☐ | Gói commission | 1,00 | **Danh sách:** lọc theo danh mục. **Thêm:** chọn danh mục rồi nhập ảnh, giá, slot, tùy chọn và mô tả qua FreeTextBox. **Sửa:** đổi giá hoặc tùy chọn và mở trang khách để kiểm tra. **Xóa:** xác nhận xóa mềm và kiểm tra gói biến mất khỏi bảng giá. Mỗi thao tác 0,25. |
| ☐ | Tài khoản | 1,00 | **Danh sách:** tìm email và lọc tài khoản khóa. **Thêm:** tạo khách thử rồi đăng nhập. **Sửa:** sửa tên, khóa và mở khóa. **Xóa:** xác nhận xóa khách không có đơn mở, sau đó xem trong bộ lọc **Đã xóa**. Mỗi thao tác 0,25. |
| ☐ | Đơn commission | 1,00 | **Danh sách:** lọc theo trạng thái. **Thêm:** tạo hộ khách với báo giá và xác nhận điều khoản. **Sửa:** chuyển trạng thái, xác nhận tiền cọc bằng admin, đăng tiến độ có ảnh và mở dòng thời gian bằng tài khoản khách. **Xóa:** lưu trữ một đơn đã hủy, sau đó xem lại bằng bộ lọc. Mỗi thao tác 0,25. |
| ☐ | Đánh giá | 1,00 | **Danh sách:** lọc chờ duyệt. **Thêm:** admin nhập một nhận xét. **Sửa:** chỉnh nội dung, duyệt để thấy ở trang gói và ẩn để gỡ khỏi trang khách. **Xóa:** xác nhận xóa mềm rồi xem bộ lọc **Đã xóa**. Mỗi thao tác 0,25. |
| ☐ | Bố cục và màu sắc | 0,25 | Mở dashboard, bảng và form quản trị ở 390, 768 và 1440 px. Sidebar, bộ lọc, nhãn và nút dễ đọc. Bảng rộng cuộn trong khung, toàn trang giữ vừa màn hình. Dùng Tab để kiểm tra thứ tự focus. |

## Kiểm tra trước khi bàn giao

| Đã kiểm | Tình huống | Kết quả cần thấy |
| --- | --- | --- |
| ☐ | Một đơn từ đặt đến đánh giá | Khách gửi yêu cầu. Staff nhận đơn, admin ghi nhận cọc, staff đăng tiến độ rồi gửi duyệt. Khách có thể yêu cầu sửa, mỗi lần trừ một lượt, sau đó duyệt. Staff tải file hoàn thiện. Admin xác nhận khoản còn lại, staff đánh dấu đã giao và khách gửi đánh giá. Staff duyệt nhận xét, trang khách cập nhật. |
| ☐ | Ảnh, file và quyền truy cập | Chủ đơn xem được ảnh tham chiếu và ảnh tiến độ được bật. Tài khoản khác nhận 404 với cùng liên kết. Liên kết file bàn giao trả 404 trước khi đủ tiền, sau đó chỉ phục vụ chủ đơn. |
| ☐ | Biểu mẫu và thao tác đồng thời | Gửi POST thiếu CSRF nhận 403. Mở cùng một bản ghi ở hai tab, lưu ở tab đầu rồi thử lưu ở tab sau để kiểm tra thông báo dữ liệu vừa thay đổi. |
| ☐ | Phiên bản điều khoản | Admin tạo, sửa và áp dụng bản nháp. Trang điều khoản công khai hiện bản mới, đơn cũ vẫn mở bản khách đã đồng ý. Xóa một bản nháp riêng. |
| ☐ | Liên hệ | Gửi một thư từ chân trang. Admin xem thư ở **Liên hệ** và đánh dấu đã đọc. Sau đó bộ lọc **Chưa đọc** ẩn thư đó. |
| ☐ | Cây Git phát hành | Chạy mục **main-no-plans** trên nhánh phát hành. Kiểm tra các tệp plan, log, cache và thư mục kiểm thử cục bộ không có trong cây Git của bản phát hành. |

### Ghi nhận buổi demo

| Mục | Kết quả |
| --- | --- |
| Commit / ngày kiểm tra | |
| Môi trường Windows, Visual Studio và LocalDB | |
| Trình duyệt / độ rộng đã kiểm | |
| Dòng chưa đạt hoặc cần làm lại | |

[Hướng dẫn sử dụng có ảnh](huong-dan-su-dung.md)
