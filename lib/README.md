# Thư viện bắt buộc từ LTWEB

Đồ án bắt buộc dùng hai DLL trong tài liệu học phần LTWEB (`LTWEB/FreeTextBox.dll`, `LTWEB/SqlDataAccess.dll`).
Hai tệp được chép nguyên trạng vào thư mục này. Website có `src/NaSmith.Web/Bin/*.dll.refresh` trỏ về
`..\..\lib\...`, nên khi build Visual Studio tự chép lại DLL vào `Bin`. `Bin` cũng commit sẵn hai DLL, giống BCrypt
(mục 1.1 của plan), để bản clone hoặc ZIP chạy được ngay. Không sửa, không thay bằng bản khác. Kiểm tra SHA-256
trước khi bàn giao.

| Tệp | Assembly | Phiên bản | SHA-256 | Kích thước |
| --- | --- | --- | --- | --- |
| `FreeTextBox.dll` | `FreeTextBox, PublicKeyToken=5962a4e684a48b87` | 3.1.6.34851 (2006) | `a00a90896657487e4e136d5a204e519c8fe09dd6dd824be26c6b367e19c1d2d4` | 753 664 byte |
| `SqlDataAccess.dll` | `SqlDataAccess`, không ký tên mạnh | 1.0.0.0 (2007) | `abda7115ebfdf2f4ff5baf4897d4a75c99fb0ae4e609072efecf1ff091f3ebb8` | 24 576 byte |

```powershell
Get-FileHash lib\*.dll, src\NaSmith.Web\Bin\FreeTextBox.dll, src\NaSmith.Web\Bin\SqlDataAccess.dll -Algorithm SHA256
```

## SqlDataAccess 1.0.0.0

- Lớp tĩnh `DataAccess.SqlDataAccess` theo dạng Data Access Application Block: `ExecuteDataset`, `ExecuteNonQuery`,
  `ExecuteScalar`, `ExecuteReader`. Các hàm nhận chuỗi kết nối, `SqlConnection` hoặc `SqlTransaction`.
- Mọi DAO kế thừa `App_Code/DAO_CoSo.cs`. Lớp này gọi `SqlDataAccess` với `CommandType.StoredProcedure` và tham số có
  kiểu, kể cả tham số bảng (`SqlDbType.Structured`). DAO không tự tạo `SqlCommand`.
- Thời gian chờ lệnh là mặc định của thư viện (30 giây). Thời gian chờ kết nối đặt trong chuỗi kết nối.
- DLL được biên dịch cho CLR 2.0 nhưng vẫn chạy trên .NET Framework 4.8 vì được nạp cùng tiến trình.

## FreeTextBox 3.1.6 (bản miễn phí)

- Đây là trình soạn thảo HTML cho Web Forms (`FreeTextBoxControls.FreeTextBox`). Chỉ dùng chức năng của bản miễn phí
  nên không cần khóa giấy phép.
- Dùng trong quản trị để soạn **mô tả gói commission** (F05). Thanh công cụ chỉ gồm đậm, nghiêng, gạch chân, danh
  sách, liên kết, xóa định dạng và hoàn tác. Không bật chế độ HTML, không bật thư viện ảnh vì ảnh portfolio quản lý
  riêng.
- Bản 2006 nhận diện trình duyệt theo User-Agent cũ nên bỏ thanh công cụ trên Chrome, Edge và Safari. Cần đánh dấu
  lại trình duyệt sau `OnInit` của control và vá script khởi tạo, như cách GemWorld đã làm.
- Nội dung gửi lên phải qua bộ lọc HTML theo danh sách cho phép trước khi lưu và một lần nữa khi hiển thị. Chỉ control
  soạn thảo tắt request validation (`ValidateRequestMode="Disabled"`). Các ô khác vẫn để ASP.NET chặn thẻ HTML.
