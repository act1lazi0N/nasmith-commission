# Kế hoạch xây dựng CommissionNaSmith

Website bán tranh vẽ commission của họa sĩ NaSmith. Kiến trúc và cách chạy tham chiếu PetDream tại commit `e679995` trên `staging`. Bộ bài mẫu LTWEB đính kèm minh họa cách viết biểu mẫu, xử lý postback và lấy dữ liệu trong Web Forms (mục 1.3). Ảnh Luna Art và AgentQL là tham chiếu thiết kế giao diện khách (mục 1.4). Tiêu chí nghiệm thu nằm ở mục 0.

NaSmith nạp database bằng `nap-database.cmd`, sau đó mở solution trong Visual Studio và chọn **View in Browser**.

---

## 0. Tiêu chí chấm điểm (10 điểm) — mọi quyết định phải bám theo đây

| Phần | Điểm | Yêu cầu của bảng chấm | Module NaSmith dùng để lấy điểm |
| --- | ---: | --- | --- |
| **Giao diện khách** | **4** | Trang chủ 1 điểm; ít nhất 4 module khác, mỗi module 0,75. Chấm **bố cục, màu sắc và dữ liệu mẫu đầy đủ**. | |
| Trang chủ | 1,00 | | Banner họa sĩ, danh mục nổi bật, gói nổi bật, portfolio mới, đánh giá đã duyệt — tất cả lấy từ seed. |
| Module khách 1 | 0,75 | | **Bảng giá / danh mục gói**: tìm, lọc danh mục, khoảng giá, sắp xếp, phân trang. |
| Module khách 2 | 0,75 | | **Chi tiết gói**: ảnh portfolio, mô tả, giá, tùy chọn, slot còn lại, đánh giá. |
| Module khách 3 | 0,75 | | **Giỏ commission**: thêm, sửa tùy chọn, xóa, tạm tính. |
| Module khách 4 | 0,75 | | **Gửi yêu cầu + xem đơn của tôi**: brief, ảnh tham chiếu, đồng ý điều khoản, lịch sử, chi tiết đơn có **dòng thời gian tiến độ**, hủy. |
| (dự phòng) | — | | **Điều khoản dịch vụ**, Portfolio, Liên hệ, Tài khoản: làm đủ đẹp để thay thế nếu một module trên bị trừ. |
| **Quản trị** | **6** | Đăng nhập 0,5; phân quyền 0,25; **5 module có danh sách/thêm/sửa/xóa**, mỗi module 1 điểm (mỗi thao tác 0,25); bố cục và màu sắc 0,25. | |
| Đăng nhập | 0,50 | | Admin và staff đăng nhập, vào dashboard. |
| Phân quyền | 0,25 | | Khách bị chặn `/Admin`; staff bị chặn module tài khoản và sửa giá; kiểm tra phía server. |
| Module QT 1 | 1,00 | | **Danh mục**: danh sách / thêm / sửa / xóa mềm. |
| Module QT 2 | 1,00 | | **Gói commission** (kèm ảnh portfolio, tùy chọn): danh sách / thêm có ảnh / sửa / xóa mềm. |
| Module QT 3 | 1,00 | | **Tài khoản**: danh sách / tạo / sửa vai trò–trạng thái / xóa mềm. |
| Module QT 4 | 1,00 | | **Đơn commission**: danh sách / tạo hộ khách / sửa (chuyển trạng thái, xác nhận thanh toán, **đăng cập nhật tiến độ**) / lưu trữ đơn đã hủy. |
| Module QT 5 | 1,00 | | **Đánh giá**: danh sách / admin nhập / sửa–duyệt–ẩn / xóa mềm. |
| Bố cục, màu sắc | 0,25 | | Sidebar, dashboard, bảng cuộn, form; đúng ở 390, 768, 1440 px. |

Quy tắc bắt buộc:

- **Mỗi module quản trị phải có đủ 4 nút: danh sách, thêm, sửa, xóa.** Thiếu một nút là mất 0,25. "Xóa" làm bằng xóa mềm/lưu trữ nhưng trên giao diện vẫn phải là thao tác xóa rõ ràng.
- **Dữ liệu mẫu đầy đủ**: seed đủ cho mọi trang khách và mọi module quản trị không bị trống khi chấm (danh mục, gói, ảnh, đánh giá đã duyệt, đơn ở nhiều trạng thái).
- **Làm phần có điểm trước.** Theo dõi tiến độ và trang điều khoản nằm trong module có điểm (khách 4, QT 4). Duyệt phác thảo, file bàn giao, sửa điều khoản trong quản trị, liên hệ, dashboard số liệu chỉ làm sau khi 4 + 6 điểm ở trên đã chạy được.
- Mỗi PR feature phải ghi rõ nó lấy dòng điểm nào trong bảng này.

---

## 1. Học gì từ PetDream (staging)

### Giữ nguyên

| Hạng mục | Cách PetDream làm | Áp dụng cho NaSmith |
| --- | --- | --- |
| Nền tảng | ASP.NET Web Site, .NET Framework 4.8, C#, SQL Server LocalDB, IIS Express. Không ORM, không SPA. | Giữ nguyên. |
| Luồng code | `.aspx` → `.aspx.cs` → `DAO_*` → stored procedure | Giữ nguyên. `DAO_CoSo` trả `SqlConnection` chưa mở, `using`, `SqlParameter` có kiểu, timeout 15 giây. |
| Quy ước | Tên nghiệp vụ tiếng Việt không dấu, tiền tố `txt_`, `btn_`, `grv_`…, 4 dấu cách, `.editorconfig` UTF-8 | Giữ nguyên. |
| Bảo mật | BCrypt `EnhancedHashPassword`, Forms Auth cookie HttpOnly + SameSite Lax 30 phút, `PhienBanXacThuc` vô hiệu ticket cũ, CSRF base page `TrangCoCsrf`, giới hạn đăng nhập theo tài khoản/IP | Giữ nguyên, đổi tên khóa/cookie sang `NaSmith`. |
| Phân quyền | Guard tập trung trong `Application_PostAuthenticateRequest` + `Admin/Web.config` | Giữ nguyên, thêm vùng file giao hàng chỉ chủ đơn đã thanh toán đủ được tải. |
| Upload | Kiểm magic bytes, giới hạn dung lượng/cạnh/pixel, vẽ lại thành PNG, lưu `App_Data/Uploads`, phục vụ ảnh công khai qua `.ashx` chỉ nhận mã 32 hex | Dùng bộ kiểm tra ảnh cho portfolio, ảnh tham chiếu và ảnh tiến độ. Handler của ảnh riêng và file bàn giao kiểm tra quyền theo từng đơn trước khi trả tệp. |
| Đơn hàng | Transaction `UPDLOCK, HOLDLOCK`, `MaGuiLap` chống gửi lặp, báo `gia_doi`, bản chụp tên/giá vào chi tiết đơn, mã đơn computed column | Giữ nguyên mô hình, đổi giữ chỗ cá thể thành **giữ slot commission**. |
| Xóa | Xóa mềm, lưu trữ thay vì xóa, bảo vệ admin hoạt động cuối | Giữ nguyên. |
| Lỗi | 400 đầu vào sai, 404 không tồn tại, 503 khi SQL/cấu hình lỗi, không tự tạo dữ liệu giả | Giữ nguyên. |
| SQL | Schema/procedure/seed tách file, chạy lại an toàn (`IF OBJECT_ID`, `CREATE OR ALTER`), seed không ghi đè dữ liệu đã sửa | Giữ nguyên. |
| Cấu hình | `Web.config` trỏ `ConnectionStrings.example.config` (LocalDB, Windows Auth, không mật khẩu) | Giữ nguyên. |
| Chạy | Visual Studio, View in Browser / Ctrl+F5, HTTP `localhost:8088` | Giữ nguyên. |
| Git | `develop` → `staging` → `main`, nhánh `features/*`, kế hoạch chỉ trên `develop`, CI `main-no-plans` | Giữ nguyên. |
| Nghiệm thu | `docs/demo-acceptance.md` ánh xạ từng dòng bảng chấm, tài khoản demo `*.test`, SQL demo chạy lại được | Giữ nguyên. |

### Sửa lại

1. **Thứ tự nạp database.** Tại `e679995`, PetDream chạy thủ công 18 file (022 chạy thứ 6, 010 sau 011, chạy lại 002 phải chạy lại 011). `staging` cục bộ tại `b3d749c` có thêm `reset-database`, mặc định xóa rồi dựng lại database. NaSmith đánh số file theo thứ tự phụ thuộc và dùng `nap-database` để chạy lại an toàn, giữ dữ liệu hiện có (mục 3).
2. **BCrypt cần có mặt trong `Bin` ngay khi mở website từ bản clone mới** (mục 1.1).
3. **Hai cổng, hai giao thức trong tài liệu** (mục 1.2).

### 1.1 BCrypt: không cần vào NuGet nữa

Ở PetDream, `.gitignore` bỏ qua `Bin/*` và chỉ giữ `Bin/*.dll.refresh`. DLL chỉ có trong `Bin` khi Visual Studio restore package vào `packages/` **rồi** build chép sang `Bin`. Thiếu một bước (restore không chạy, hoặc View in Browser trước khi build) là `App_Code` không biên dịch được vì không thấy `BCrypt`. Gỡ/cài lại trong NuGet Manager chữa được vì thao tác đó chép thẳng DLL vào `Bin`.

Cách làm của NaSmith, đơn giản nhất: **commit sẵn DLL vào `Bin`**, giống PetDream đã commit jQuery vào `Scripts/vendor`.

Năm DLL lấy theo bộ phiên bản đã kiểm tra trong `packages.config` và `Bin` của PetDream. Cột assembly là phiên bản dùng cho binding redirect.

| DLL | Phiên bản gói NuGet | Phiên bản assembly |
| --- | --- | --- |
| `BCrypt-Net-Next.dll` | 4.2.0 | 4.2.0.0 |
| `System.Buffers.dll` | 4.6.1 | 4.0.5.0 |
| `System.Memory.dll` | 4.6.3 | 4.0.5.0 |
| `System.Numerics.Vectors.dll` | 4.6.1 | 4.1.6.0 |
| `System.Runtime.CompilerServices.Unsafe.dll` | 6.1.2 | 6.0.3.0 |

- Lưu các DLL trên vào `Bin/` cùng giấy phép đi kèm từng gói. Đăng ký `jQuery 3.7.1` từ `Scripts/vendor` qua `ScriptManager` để Web Forms dùng tệp local cho validation.
- `.gitignore` không chặn `Bin/*.dll`; chỉ bỏ qua `Bin/*.pdb`, `Bin/*.xml` và output build.
- Binding redirect giữ trong `Web.config` như PetDream.
- Clone về, mở solution, View in Browser là chạy, không cần mạng hay NuGet.
- Nâng phiên bản: tải package từ nuget.org, thay DLL trong `Bin`, cập nhật bảng phiên bản trong `README` và binding redirect, cùng một commit.

**Thư viện bắt buộc từ LTWEB (yêu cầu mới, 2026-12-03).** Đồ án phải dùng **FreeTextBox 3.1.6** (bản miễn phí) và **SqlDataAccess 1.0.0.0**, chép nguyên trạng từ `LTWEB/FreeTextBox.dll` và `LTWEB/SqlDataAccess.dll`. Hai DLL nằm ở `lib/`; `lib/README.md` ghi phiên bản, SHA-256 và cách dùng. `Bin` có `*.dll.refresh` trỏ về `..\..\lib\` và commit sẵn chính DLL đó, giống BCrypt ở trên.

| Thư viện | Dùng ở đâu | Feature |
| --- | --- | --- |
| SqlDataAccess | `DAO_CoSo` gọi `DataAccess.SqlDataAccess.ExecuteDataset/ExecuteNonQuery/ExecuteScalar` với `CommandType.StoredProcedure` và tham số có kiểu, kể cả tham số bảng. Không DAO nào tự tạo `SqlCommand`. Giữ nguyên chữ ký `TruyVan` để các DAO cũ không phải sửa. | Chuyển ngay sau khi F04 xong, cùng nhánh `features/dat-commission`. |
| FreeTextBox | Ô **Mô tả** trong form quản trị Gói commission. Thanh công cụ tối giản, không chế độ HTML, không thư viện ảnh. Lọc HTML theo danh sách cho phép trước khi lưu và khi hiển thị ở `ChiTietGoi.aspx`. Có lớp vá tương thích trình duyệt mới. | F05. |

### 1.2 Chỉ một cổng: HTTP 8088

Website khởi động bằng Web Preview của Visual Studio (chuột phải `Default.aspx` → **View in Browser**, hoặc Ctrl+F5).

- `CommissionNaSmith.sln`: `VWDPort = "8088"`, `UseIISExpress = "true"`, không có `SSLEnabled`/`SSLPort`.
- `README` và `demo-acceptance.md` chỉ ghi `http://localhost:8088/`.
- Forms Auth và `httpCookies` không bật `requireSSL` vì chỉ chạy HTTP localhost.
- Repo không có thư mục `.claude` hay cấu hình riêng cho công cụ nào ngoài Visual Studio.

### 1.3 Học gì từ bộ bài mẫu LTWEB

Các đường dẫn dưới đây tính từ thư mục con `LTWEB/` chứa `Admin.sln` trong gói đính kèm.

| Mẫu trong LTWEB | Cách áp dụng cho NaSmith |
| --- | --- |
| `Admin.sln`, `Admin/nhomtintuc.aspx` và `.aspx.cs` minh họa Web Site với `CodeFile`, `Inherits` và sự kiện `OnClick`. | F00 dùng đường dẫn solution tương đối, .NET Framework 4.8 và một `<form runat="server">` trên mỗi trang đã ghép Master Page. |
| `Admin/tintuc.aspx.cs` lấy nhóm tin từ SQL, nạp `DropDownList` trong `!IsPostBack`, hiển thị tên và dùng ID làm giá trị. Kết quả từ DAO được gắn vào `GridView`. | F05 áp dụng quan hệ **Danh mục → Gói commission**. Nạp danh mục và danh sách lần đầu, kiểm tra lại ID danh mục còn hoạt động khi lưu và nạp lại danh sách sau khi lưu thành công. Dùng `DataKeyNames` nếu dùng `GridView`; thao tác sửa/xóa xác định bản ghi theo ID và kiểm tra quyền phía server. |
| `Admin/App_Code/DAO_TIN_TUC.cs` minh họa lớp DAO gọi các procedure đọc và ghi. `Admin/App_Code/DAO_NHOM_TIN.cs` gọi `sp_Themoi_TV`, procedure thêm thành viên trong `Admin/SQLQuery2.sql`. | Giữ luồng Web Forms → DAO → procedure. NaSmith dùng ADO.NET với tham số có kiểu và đặt tên procedure theo từng nghiệp vụ. Nghiệm thu từ database mới để kiểm tra script đã nạp đủ schema, procedure và seed mà DAO cần. |
| `Bai1.aspx.cs` và `bai2.aspx.cs` tính thành tiền trong sự kiện postback. | F03 tính tạm tính bằng `decimal` ở server. Form gửi ID gói, ID tùy chọn và số lượng. Server kiểm tra lựa chọn thuộc gói và lấy giá hiện hành từ database. |
| `Admin/tintuc.aspx` có validator, `FileUpload` và FreeTextBox. Trang đăng ký dùng validator, còn trang đăng nhập đối chiếu thông tin viết sẵn trong code. | Kiểm tra biểu mẫu ở server trước khi gọi DAO. Dùng Forms Auth và BCrypt cho tài khoản, bộ xử lý ảnh theo mẫu PetDream, văn bản thuần và HTML encode cho nội dung điều khoản. |

`SqlDataAccess.dll` (assembly `1.0.0.0`) là thư viện DAO của bài mẫu. `FreeTextBox.dll` (assembly `3.1.6.34851`) phục vụ trình soạn thảo tin tức. `Admin/Bin` của mẫu còn có `App_Licenses.dll` đi cùng `licenses.licx`. Phần phụ thuộc thêm vào `Bin` của NaSmith bám theo bảng ở mục 1.1.

### 1.4 Phong cách giao diện sáng của NaSmith

Sáu ảnh Luna Art gợi ý sắc tím, khoảng trắng và cách đặt tranh làm trọng tâm của Gallery. Ảnh AgentQL gợi ý thứ tự đọc cho trang chủ gồm tiêu đề ở giữa, mô tả ngắn, cụm nút và phần trình diễn ngay bên dưới. NaSmith dùng bố cục này trên nền trắng với tím mận làm điểm nhấn và dải tranh commission mang nhận diện riêng. Ảnh demo lấy từ nguồn có giấy phép và hiển thị ghi công.

| Ảnh tham chiếu | Cách áp dụng cho NaSmith |
| --- | --- |
| 1. Đăng ký · thẻ trắng đặt trên nền minh họa | F02 cho biểu mẫu nổi bật trên nền sáng, dùng một mảng tranh ở đầu thẻ hoặc cạnh form. Đặt nhãn cố định phía trên từng ô và một nút **Đăng ký** rõ ràng. |
| 2. Đặt commission · quy trình cạnh biểu mẫu | F04 đặt tóm tắt gói và các bước đặt tranh bên cạnh form brief trên màn hình rộng. Dùng bố cục một cột trên điện thoại. Form hiển thị ảnh tham chiếu, trạng thái từng trường và mục đồng ý điều khoản trước nút **Gửi yêu cầu**. |
| 3. Gallery · bộ lọc, lưới tranh và thông tin nhận đơn | F01 ưu tiên diện tích cho lưới ảnh, tên gói, giá và slot còn lại. Đặt lọc danh mục và khoảng giá cạnh lưới trên desktop. Đưa bộ lọc vào vùng có thể mở trên màn hình nhỏ và đưa trạng thái nhận đơn lên đầu trang. |
| 4. Đăng nhập · vùng minh họa tách khỏi biểu mẫu | F02 dùng chung khung với đăng ký. Trên desktop, tranh có thể nằm ở cột phụ. Trên điện thoại, ưu tiên đưa các trường và nút đăng nhập vào tầm nhìn đầu tiên. |
| 5. Bảng giá · nhóm giá và điều khoản để dễ quét | F01 nhóm gói theo danh mục, hiển thị giá và phụ phí rõ đơn vị VNĐ. Nếu dữ liệu có nhiều mức giá cần đối chiếu, dùng bảng có tiêu đề cột rõ ràng. Đặt liên kết đến điều khoản hiện hành gần phần giá. |
| 6. Thông tin họa sĩ · ảnh đại diện, mô tả và trạng thái | F01 dùng một khối giới thiệu NaSmith ở trang chủ hoặc Portfolio, gồm ảnh, phong cách vẽ, trạng thái nhận đơn và liên kết xem tác phẩm. Số liệu công khai lấy từ hệ thống khi có dữ liệu. |

Các ảnh minh họa cách trình bày. Giá và phụ phí lấy từ dữ liệu gói. Tỷ lệ cọc, lượt sửa, thời gian và điều khoản hiển thị theo nghiệp vụ NaSmith ở mục 2 và mục 7.

**Điều chỉnh giao diện sau F01**

- Trang chủ mở bằng tiêu đề ở giữa, một phần mô tả ngắn và trạng thái nhận commission từ LocalDB. Nút tím **Xem bảng giá** mở danh sách gói. Nút **Xem tranh mẫu** đưa đến dải ảnh khi có dữ liệu.
- Đưa **Ảnh mẫu mới** ngay dưới phần mở đầu. Trên desktop, tối đa ba tranh đặt trong các khung trắng, khung giữa rộng hơn khi có đủ ba tranh. Mỗi khung dẫn đến gói tương ứng và hiển thị ghi công. Trên điện thoại, dải ảnh xuống một cột theo thứ tự đọc. Sau dải ảnh là danh mục và gói nổi bật.
- Bảng giá và chi tiết gói dùng cùng nền trắng, viền nhẹ, giá và liên kết màu tím. Bảng giá giữ bộ lọc cạnh lưới trên desktop và phần lọc có thể thu gọn trên điện thoại. Trang chi tiết có đường dẫn về danh mục, khung ảnh toàn cảnh và vùng giá, slot, phụ phí dễ đọc.
- Phạm vi triển khai lần này gồm Master Page khách, trang chủ, bảng giá và chi tiết gói. Giao diện dùng lại ảnh, dữ liệu và các tuyến từ F01.

**Quy ước giao diện dùng chung**

| Thành phần | Giá trị đề xuất |
| --- | --- |
| Màu nền và bề mặt | Nền trang và thẻ `#FFFFFF`, nền phụ `#F8F5FF`, viền `#E5DFEF`. Dùng sắc lavender nhẹ quanh dải tranh và các vùng cần phân tách. |
| Chữ và thao tác | Chữ chính `#231D31`, chữ phụ `#5D536C`, nút chính nền `#6741B6` chữ trắng, nút phụ viền tím. Điều hướng dùng chữ và gạch dưới để đánh dấu trang hiện tại. |
| Form và thẻ | `Segoe UI`, `system-ui`, `sans-serif`. Cỡ chữ nội dung 16 px, khoảng cách theo bội số 4 px, góc ô nhập 12 px, góc thẻ 18 px. Ô nhập có viền `#8C809E`, nhãn và chỉ báo focus nhìn rõ khi dùng bàn phím. |
| Ảnh và trạng thái | Thẻ giữ tỉ lệ khung ảnh ổn định, trang chi tiết hiển thị toàn khung tranh. Trạng thái mở, hết slot, lỗi và tiến độ có nhãn chữ đi kèm màu. Ảnh minh họa dùng văn bản thay thế phù hợp với nội dung. |

- Dùng các biến màu, kiểu nút và form chung cho hai Master Page. Quản trị dùng bảng, bộ lọc và thao tác CRUD rõ ràng theo bố cục PetDream.
- Tại 1440, 768 và 390 px, lưới gói lần lượt thử với 3, 2 và 1 cột. Điều hướng thu gọn khi thiếu chỗ. Bảng giá và bảng quản trị rộng cuộn trong vùng bảng để phần còn lại của trang vừa màn hình.

### 1.5 Phong cách "Phòng tranh biên tập" (chốt từ F03, 2026-12-02)

Khách là họa sĩ, khó tính về bố cục và màu. Họ sẽ nhìn website như nhìn một bản dàn trang: lệch lưới, ảnh bị cắt sai, màu nền làm lệch màu tranh, chữ thiếu phân cấp đều bị bắt lỗi. Phong cách được chọn là **phòng tranh biên tập**: trang web giống catalog triển lãm hoặc artbook in. Tranh là trung tâm, giao diện lùi về sau, mọi khoảng cách và đường kẻ có quy tắc. Mục này **thay thế các giá trị đề xuất ở bảng "Quy ước giao diện dùng chung"** khi hai bên khác nhau; nền trắng và tím mận ở mục 1.4 vẫn giữ.

**Sáu nguyên tắc (lý do họa sĩ quan tâm)**

| # | Nguyên tắc | Cách làm cụ thể |
| --- | --- | --- |
| 1 | **Không làm lệch màu tranh.** Nền màu quanh tranh gây tương phản đồng thời, tranh trông ám tím. | Bỏ nền lavender và gradient quanh ảnh. Tranh đặt trên **passe-partout xám trung tính** `--mat` `#F2F2F0`, viền mảnh `#DEDCD8`. Không bóng đổ màu lên ảnh, không bo góc ảnh quá 4 px. |
| 2 | **Không cắt sai tranh.** | Thẻ trong lưới dùng một tỉ lệ cố định 4:5 cho mọi gói, `object-fit: cover` với `object-position` giữ vùng mặt/nhân vật. Trang chi tiết và giỏ hiển thị **toàn khung** (`contain`) trên passe-partout, không cắt. |
| 3 | **Một lưới, một nhịp.** | Lưới 12 cột, rãnh 24 px (16 px dưới 640 px), khoảng cách theo thang 4·8·12·16·24·32·48·64·96. Mọi khối căn theo cùng đường cột; chữ thân căn trái, chỉ phần mở đầu trang chủ căn giữa. Dòng cơ sở 8 px: line-height thân 1.5 (24 px), tiêu đề làm tròn về bội số 8. |
| 4 | **Chữ có phân cấp như sách.** | Tiêu đề dùng serif biên tập: `"Iowan Old Style", "Palatino Linotype", Cambria, Georgia, serif` (đều có sẵn trên Windows/macOS và đủ dấu tiếng Việt, không tải web font để website vẫn chạy offline). Giao diện và thân bài dùng `"Segoe UI", system-ui, sans-serif`. Thang cỡ 1.25: 12 · 14 · 16 · 20 · 25 · 31 · 39 · 49 · 61 px. Nhãn nhỏ (danh mục, ghi công) viết hoa nhỏ, giãn chữ `.08em`. Giá dùng `font-variant-numeric: tabular-nums lining-nums`, căn phải trong bảng và giỏ để các chữ số thẳng cột. |
| 5 | **Một điểm nhấn màu.** | 90% là trung tính: chữ than chì `#1F1C24`, chữ phụ `#5E5868`, đường kẻ `#E4E1DC`. Tím mận `#6741B6` chỉ dành cho thao tác: liên kết, nút chính, focus, trang hiện tại. Không dùng tím làm nền trang trí. Trạng thái (còn slot, hết slot, lỗi) luôn có chữ đi kèm màu. |
| 6 | **Đường kẻ thay cho hiệu ứng.** | Phân tách bằng đường kẻ 1 px, hạn chế bóng đổ (tối đa một bóng rất nhẹ cho thẻ nổi). Bo góc nhỏ và thống nhất: nút/ô nhập 6 px, thẻ 8 px, khung tranh 2 px. Chuyển động 150 ms, tắt khi `prefers-reduced-motion`. |

**Token CSS mới (thay trong `:root`)**

```css
--paper: #FFFFFF;        /* nền trang */
--mat: #F2F2F0;          /* passe-partout quanh tranh */
--ink: #1F1C24;          /* chữ chính */
--ink-muted: #5E5868;    /* chữ phụ, ≥ 4.5:1 trên nền trắng */
--rule: #E4E1DC;         /* đường kẻ */
--frame: #DEDCD8;        /* viền khung tranh */
--accent: #6741B6;       /* tím mận: chỉ cho thao tác */
--accent-strong: #533395;
--ok: #24634E; --ok-bg: #E8F2EC;
--warn: #7A4B12; --warn-bg: #FBF1E2;
--error: #8B2C43; --error-bg: #FBECEF;
--font-display: "Iowan Old Style", "Palatino Linotype", Cambria, Georgia, serif;
--font-ui: "Segoe UI", system-ui, sans-serif;
--radius-control: 6px; --radius-card: 8px; --radius-frame: 2px;
```

Giữ tên biến cũ (`--color-*`, `--radius-input`) làm bí danh trỏ sang token mới cho tới khi mọi trang đã đổi, để không trang nào vỡ giữa chừng.

**Thành phần**

- **Khung tranh**: `figure` có passe-partout `--mat`, đệm 12–24 px theo cỡ khung, viền `--frame`, chú thích kiểu nhãn bảo tàng bên dưới: tên tác phẩm (serif), dòng ghi công nhỏ xám.
- **Thẻ gói**: ảnh 4:5 trên passe-partout, dưới là nhãn danh mục viết hoa nhỏ, tên gói serif, tóm tắt hai dòng, giá và slot cùng một hàng chân thẻ, giá căn phải.
- **Nút**: nút chính nền tím chữ trắng; nút phụ chữ tím viền `--rule`; nút nguy hiểm (Xóa) chữ `--error` không nền, chỉ hiện nền khi hover. Mọi nút cao tối thiểu 44 px.
- **Form**: nhãn trên ô, ô viền `#8C809E`, focus vòng tím 3 px cách 2 px. Lỗi nằm ngay dưới ô với chữ, không chỉ đổi màu.
- **Bảng giá tiền** (giỏ, tóm tắt): hàng mô tả bên trái, số tiền căn phải tabular, tổng tách bằng đường kẻ đôi mảnh như hóa đơn in.

**Kiểm tra trước khi giao cho khách**

1. Ở 1440, 768 và 390 px: không có cuộn ngang; mép trái của tiêu đề, ảnh và đoạn văn trong cùng một cột trùng nhau.
2. Không ảnh nào bị bo góc lớn, ám màu nền hoặc bị cắt trên trang chi tiết và giỏ.
3. Mọi giá trong một cột thẳng hàng chữ số cuối.
4. Chỉ một màu nhấn trên mỗi màn hình; trạng thái đọc được khi in đen trắng.
5. Tab qua toàn trang thấy rõ vị trí focus; tương phản chữ đạt WCAG AA.

**Phân công** (cập nhật 2026-12-02): **Codex** (`gpt-6.2-sol`, effort `xhigh`) viết toàn bộ code: SQL, C#, markup và CSS. Claude viết plan, duyệt diff, tự kiểm tra trên LocalDB và IIS Express thật rồi mới commit.

### 1.6 Trang chủ "Triển lãm" (yêu cầu của khách, 2026-12-02)

Trang chủ phải **thật ấn tượng** với một họa sĩ ngay từ màn hình đầu tiên, nhưng vẫn theo mục 1.5: tranh là nhân vật chính, hiệu ứng tiết chế, mọi thứ thẳng lưới. Ý tưởng: bước vào trang chủ giống bước vào phòng triển lãm cá nhân của NaSmith. Mục này **thay phần mở đầu căn giữa ở mục 1.4** cho trang chủ.

Mục chấm điểm: Trang chủ 1,00. Bảng chấm xem bố cục, màu sắc và dữ liệu mẫu đầy đủ. Mọi con số và tranh lấy từ LocalDB, không viết cứng.

**Thứ tự các phần (desktop 1440 px)**

| # | Phần | Bố cục và nội dung | Dữ liệu |
| --- | --- | --- | --- |
| 1 | **Hero bất đối xứng** | Lưới 12 cột. Cột trái 5 cột: nhãn nhỏ viết hoa "NaSmith · Commission đang mở" kèm chấm trạng thái, tiêu đề serif rất lớn (61 px trở lên, khoảng 96 px ở 1440) hai dòng với một từ in nghiêng màu tím, đoạn giới thiệu 2–3 câu, hai nút **Xem bảng giá** và **Xem phòng tranh**. Cột phải 7 cột: một tranh nổi bật **treo trên passe-partout** (không cắt, `contain`), bên dưới hoặc bên cạnh là nhãn bảo tàng: tên gói, danh mục, "từ … ₫", liên kết sang gói. Tranh hero không lazy-load, có kích thước giữ chỗ để không nhảy bố cục. | Gói nổi bật đầu tiên còn ảnh; trạng thái nhận đơn. |
| 2 | **Dải số liệu** | Một hàng 4 ô ngăn bằng đường kẻ mảnh, số serif lớn tabular, nhãn nhỏ: số gói đang nhận, số kiểu tranh, tổng slot còn, giá từ. | `SoGoi`, `SoDanhMuc`, `TongSlotCon`, `GiaTu` từ `sp_Catalog_TrangChu`. |
| 3 | **Phòng trưng bày** | Lưới tranh kiểu salon 6 tác phẩm mới nhất, kích thước so le: một tranh lớn chiếm 2×2 ô, các tranh còn lại nhỏ hơn, tất cả trên passe-partout cùng màu. Mỗi tranh có nhãn bảo tàng (tên tác phẩm serif, ghi công nhỏ) và dẫn đến gói. Hover: tranh nhích nhẹ, khung đậm lên; không phóng to làm vỡ ảnh. | 6 ảnh portfolio mới nhất (hiện proc lấy 3, tăng lên 6). |
| 4 | **Mục lục kiểu tranh** | Danh mục trình bày như mục lục sách: số thứ tự 01–05 serif lớn, tên danh mục, mô tả một dòng, số gói, mũi tên. Trên desktop, hover hoặc focus một dòng hiện ảnh đại diện của danh mục ở cột bên cạnh (CSS thuần, không cần JS). | Danh mục + ảnh đầu tiên của gói đầu tiên trong danh mục. |
| 5 | **Quy trình 4 bước** | Bốn cột đánh số: Chọn gói → Gửi brief và ảnh tham chiếu → Duyệt phác thảo → Nhận file hoàn thiện. Mỗi bước một câu, đường kẻ nối giữa các số. | Nội dung tĩnh, khớp luồng trạng thái mục 2. |
| 6 | **Gói nổi bật** | Giữ 3 thẻ gói hiện có, theo kiểu thẻ ở mục 1.5. | Như cũ. |
| 7 | **Đánh giá** | Khung trích dẫn serif lớn, chỉ hiện khi có đánh giá đã duyệt (F08 bổ sung dữ liệu). Chưa có dữ liệu thì ẩn hẳn, không hiện khối trống. | F08. |
| 8 | **Lời mời cuối trang** | Dải rộng nền trắng, đường kẻ trên và dưới, một câu serif lớn và nút **Đặt commission**, kèm trạng thái slot. | Trạng thái nhận đơn. |

**Chuyển động**: các phần hiện dần (mờ sang rõ, dịch lên 8–12 px, 400–600 ms, so le giữa các tranh) bằng CSS và một đoạn JS nhỏ dùng `IntersectionObserver` gắn class khi phần tử vào khung nhìn. Không có JS thì mọi thứ vẫn hiện đầy đủ. Tắt toàn bộ khi `prefers-reduced-motion: reduce`. Không parallax, không carousel tự chạy, không video nền.

**Màn hình nhỏ**: 768 px xếp hero thành hai tầng (chữ trên, tranh dưới), phòng trưng bày 2 cột. 390 px một cột, tiêu đề hero khoảng 44–48 px, dải số liệu thành lưới 2×2, mục lục không còn ảnh hover. Không cuộn ngang ở cả ba cỡ.

**Dữ liệu cần thêm** (sửa `sp_Catalog_TrangChu` trong `003_catalog_procedures.sql`, không cần cột mới): một bảng số liệu (`SoGoi`, `SoDanhMuc`, `TongSlotCon`, `GiaTu`), ảnh hero, 6 ảnh mới nhất, ảnh đại diện mỗi danh mục. Giữ thứ tự các bảng kết quả hiện có hoặc cập nhật `Default.aspx.cs` cùng lúc. `BangGia` dùng `sp_DanhMuc_DanhSachCongKhai` nên không đổi tập kết quả của proc này; ảnh danh mục lấy trong proc trang chủ.

**Nghiệm thu trang chủ**

1. Ở 1440, 768 và 390 px: màn hình đầu tiên có tiêu đề, nút và một tranh thật. Không cuộn ngang, không nhảy bố cục khi ảnh tải.
2. Mọi số trong dải số liệu khớp truy vấn trực tiếp trên LocalDB. Đổi slot trong database rồi tải lại thì số đổi theo.
3. Tranh hero và phòng trưng bày không bị cắt sai, nền quanh tranh là `--mat`, có ghi công.
4. Tab qua trang thấy rõ focus. Mục lục danh mục dùng được bằng bàn phím. Bật reduced motion thì không còn hiệu ứng.
5. Hết slot toàn bộ: nhãn trạng thái đổi thành "Tạm đóng nhận commission" và lời mời cuối trang đổi chữ thành **Xem bảng giá**. Khi còn slot, nút **Đặt commission** dẫn đến bảng giá (F04 chưa có trang đặt riêng).

---

## 2. Phạm vi nghiệp vụ

**Giả định mặc định** (cần chốt ở mục 7): bán **commission vẽ theo yêu cầu**, tranh số, giao file qua website, thanh toán chuyển khoản do admin xác nhận thủ công. Không tích hợp cổng thanh toán.

### Vai trò

- `khach`: xem portfolio và bảng giá, cấu hình commission, gửi yêu cầu, đặt cọc, duyệt phác thảo, yêu cầu sửa, tải file, đánh giá.
- `staff` (trợ lý): xử lý đơn, cập nhật tiến độ, duyệt đánh giá. Không sửa giá, không quản lý tài khoản.
- `admin` (NaSmith): toàn quyền, bật/tắt nhận commission, xác nhận thanh toán.

### Ánh xạ với PetDream

| PetDream | NaSmith | Ghi chú |
| --- | --- | --- |
| `LOAI` | `DANH_MUC` (headshot, bán thân, toàn thân, chibi, minh họa có nền) | |
| `THU_CUNG` (bán một lần) | `GOI_COMMISSION` (bán nhiều lần, giới hạn **slot**) | Thay `giu_cho/da_ban` bằng `SoSlot`, `SoSlotDangDung`. |
| `ANH_THU_CUNG` | `ANH_PORTFOLIO` | Ảnh mẫu có watermark khi hiển thị. |
| — | `TUY_CHON` (thêm nhân vật, nền chi tiết, giao gấp, bản quyền thương mại) | Giá cộng thêm. |
| Giỏ theo Session | Giỏ Session chứa cấu hình commission (gói + tùy chọn + số nhân vật) | Giữ để đúng tiêu chí "Giỏ hàng". |
| Đặt COD, phí giao 30.000đ | Gửi yêu cầu + brief + ảnh tham chiếu, cọc 50% chuyển khoản | Không có phí giao. |
| `DON_HANG` | `DON_COMMISSION` | Mã `NS000001`. |
| — | `LICH_SU_TRANG_THAI` (đơn, trạng thái cũ → mới, người đổi, thời điểm) | Ghi tự động trong procedure chuyển trạng thái. |
| — | `TIEN_DO` (đơn, tiêu đề, ghi chú, ảnh WIP, người đăng, thời điểm, hiển thị cho khách) | Admin/staff đăng; khách xem trong chi tiết đơn. |
| — | `DIEU_KHOAN` (phiên bản, nội dung, ngày hiệu lực, đang áp dụng) | Trang công khai `/DieuKhoan.aspx`. |
| — | `DON_COMMISSION.DieuKhoanId` + `NgayDongY` | Lưu phiên bản điều khoản khách đã đồng ý lúc đặt. |
| — | `THANH_TOAN` (cọc / còn lại, số tiền, mã chuyển khoản, người xác nhận) | Chỉ ghi nhận. |
| — | `FILE_BAN_GIAO` | Tải qua handler, chỉ chủ đơn đã thanh toán đủ. |
| `DANH_GIA` | Giữ nguyên | |
| Liên hệ không lưu | Liên hệ có lưu (`LIEN_HE`) | Admin đọc trong quản trị. |

### Luồng trạng thái đơn

```text
cho_xac_nhan ─┬─> tu_choi
              └─> cho_dat_coc ─> dang_phac_thao ─> cho_duyet_phac_thao ─┬─> dang_phac_thao (khách yêu cầu sửa, trừ lượt)
                                                                        └─> dang_hoan_thien ─> cho_thanh_toan ─> da_giao
hủy được ở cho_xac_nhan / cho_dat_coc -> da_huy, trả slot
```

`sp_DonHang_ChuyenTrangThai` của PetDream đối chiếu trạng thái cũ dưới khóa giao dịch. Stored procedure của NaSmith giữ cách kiểm tra đó, bổ sung `PhienBan` của đơn và ghi `LICH_SU_TRANG_THAI` trong cùng giao dịch sau khi xác nhận quyền thao tác.

### Theo dõi tiến độ từng đơn (yêu cầu của khách, 2026-11-30)

- **Khách** mở *Đơn của tôi → chi tiết đơn* thấy:
  - Thanh bước (stepper) các giai đoạn ở luồng trên, bước hiện tại tô màu, bước đã qua có ngày giờ (lấy từ `LICH_SU_TRANG_THAI`).
  - Dòng thời gian các cập nhật `TIEN_DO` mới nhất lên đầu: tiêu đề, ghi chú, ảnh WIP (nếu có), thời điểm.
  - Số lượt sửa còn lại, số tiền đã cọc / còn lại.
- **Admin/staff** trong *Quản trị → Đơn → chi tiết* có form "Đăng cập nhật tiến độ" (tiêu đề, ghi chú, ảnh tùy chọn) và nút chuyển trạng thái. Cả hai ghi vào lịch sử trong cùng procedure. Sửa/ẩn một cập nhật đăng nhầm được, không xóa cứng.
- Ảnh WIP lưu `App_Data/Uploads`, phục vụ qua handler **chỉ cho chủ đơn và admin/staff**, có watermark. Không xuất hiện ở trang công khai.
- Khách vào đơn của người khác: 404 (giống PetDream).
- Seed/demo: mỗi trạng thái có ít nhất một đơn, đơn đang vẽ có 2–3 cập nhật tiến độ, để lúc chấm dòng thời gian không trống.
- Không gửi email/thông báo đẩy (ngoài phạm vi). Khách xem bằng cách mở trang đơn; danh sách đơn hiện nhãn "Có cập nhật mới" khi có `TIEN_DO` sau lần xem gần nhất.

### Điều khoản dịch vụ (yêu cầu của khách, 2026-11-30)

- Trang công khai `/DieuKhoan.aspx`, link ở footer, ở trang chi tiết gói và ở form gửi yêu cầu. Nội dung lấy từ phiên bản `DIEU_KHOAN` đang áp dụng.
- Seed một phiên bản mẫu gồm các mục: phạm vi dịch vụ, quy trình và thời gian, đặt cọc và thanh toán, số lượt sửa, hủy và hoàn cọc, quyền sử dụng (cá nhân / thương mại), nội dung từ chối nhận vẽ, bảo mật thông tin. **Đây là nội dung mẫu cho đồ án, không phải văn bản pháp lý**; khách/NaSmith duyệt lại câu chữ.
- Form gửi yêu cầu bắt buộc tích "Tôi đã đọc và đồng ý Điều khoản dịch vụ". Procedure đặt đơn kiểm tra lại phía server và lưu `DieuKhoanId`, `NgayDongY` vào đơn. Chi tiết đơn có link tới đúng phiên bản khách đã đồng ý.
- Nội dung lưu dạng văn bản thuần, mỗi mục một tiêu đề + đoạn; hiển thị bằng HTML encode, không cho nhập HTML.
- (Thêm, F09) Admin quản lý phiên bản điều khoản: danh sách / tạo bản mới / sửa bản nháp / xóa bản nháp / áp dụng. Đủ 4 thao tác nên dùng làm module quản trị dự phòng.

---

## 3. Script nạp database

Chỉ có **một** script, nằm trong `database/`:

| File | Việc làm |
| --- | --- |
| `database/nap-database.ps1` | Khởi động LocalDB `MSSQLLocalDB` (`SqlLocalDB start`), chạy lần lượt mọi file `database/*.sql` theo tên (đã đánh số đúng thứ tự) bằng `sqlcmd -S "(localdb)\MSSQLLocalDB" -E -b -I -f 65001 -i <file>`. Dừng ở file đầu tiên lỗi và in tên file. Tham số `-Demo` chạy thêm `database/demo/*.sql`. |
| `database/nap-database.cmd` | Nhấp đúp để chạy: `powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0nap-database.ps1" %*` rồi `pause`. Không đổi ExecutionPolicy của máy. |

Yêu cầu:

- Viết cho Windows PowerShell 5.1, `$ErrorActionPreference = 'Stop'`, kiểm tra `$LASTEXITCODE` sau mỗi `sqlcmd`.
- Chạy lại an toàn nhờ các file SQL vốn chạy lại được (như PetDream). Không `DROP DATABASE`, không `TRUNCATE`.
- Thiếu `sqlcmd` hoặc `SqlLocalDB` thì báo bằng tiếng Việt cần cài gì, không tự tải.
- F00 kiểm tra nạp thành công schema nền. Từ F01, cuối script in số danh mục, số gói, số ảnh để đối chiếu với README.
- Vẫn chạy tay được trong SSMS theo đúng thứ tự tên file nếu không muốn dùng script.

Tài khoản demo làm như PetDream: đăng ký qua `/DangKy.aspx` bằng email `demo-*@nasmith.test`, rồi chạy `nap-database.cmd -Demo` để cấp vai trò admin/staff và tạo đơn mẫu.

---

## 4. Cấu trúc thư mục

```text
CommissionNaSmith.sln  # VWDPort 8088, không SSL
src/NaSmith.Web/
  App_Code/            # DAO_*, TrangCoCsrf, XacThucTaiKhoan, XuLyAnh (watermark), GioCommission
  Admin/               # Admin.master, Web.config phân quyền, các trang quản trị
  Controls/            # TheGoiCommission.ascx, BieuMauDanhGia.ascx, ThanhTienDo.ascx
  Bin/                 # BCrypt + dependency DLL được commit (mục 1.1)
  App_Data/            # Uploads (không commit)
  Content/ Images/ Scripts/vendor/
  AnhTaiLen.ashx       # ảnh public đã watermark
  TaiFile.ashx         # file bàn giao, kiểm quyền chủ đơn + đã thanh toán
database/
  nap-database.ps1  nap-database.cmd
  001_database.sql  002_... (đánh số đúng thứ tự chạy)
  demo/
docs/architecture.md  docs/demo-acceptance.md  docs/plans/ (chỉ trên develop)
.github/workflows/main-no-plans.yml
```

---

## 5. Lộ trình theo feature

Mỗi feature một nhánh `features/<ten>` từ `develop`, PR vào `develop`; gom vào `staging` để nghiệm thu, lên `main` qua `release/*` không chứa `docs/plans`.

Thứ tự ưu tiên theo điểm (mục 0): F00–F08 lấy đủ 10 điểm; F09–F10 là phần thêm, chỉ làm khi F00–F08 đã nghiệm thu.

| # | Nhánh | Nội dung | Điểm lấy được | Kết thúc khi |
| --- | --- | --- | --- | --- |
| F00 | `features/nen-tang` | Solution (`VWDPort 8088`, không SSL), Web Site, BCrypt DLL trong `Bin`, Master Page khách/quản trị, CSS chung theo mục 1.4, `.editorconfig`, `.gitignore`, CI `main-no-plans`, `001_database.sql`, `nap-database.ps1/.cmd` | Nền cho "bố cục, màu sắc" | Clone mới, không mở NuGet: chạy `nap-database.cmd`, View in Browser ra `http://localhost:8088/`. |
| F01 | `features/danh-muc-portfolio` | `DANH_MUC`, `GOI_COMMISSION`, `TUY_CHON`, `ANH_PORTFOLIO`, seed ~5 danh mục / 12 gói có ảnh, trang chủ, bảng giá có lọc/sắp xếp/phân trang, chi tiết gói, watermark | Trang chủ 1,00 + Bảng giá 0,75 + Chi tiết 0,75 | Ba trang đầy dữ liệu seed, đẹp ở 3 kích thước màn hình. |
| F02 | `features/tai-khoan` | Đăng ký/đăng nhập email hoặc SĐT, hồ sơ, đổi mật khẩu, CSRF, giới hạn đăng nhập, guard `/Admin` theo vai trò | Đăng nhập QT 0,50 + Phân quyền 0,25 | Khách bị chặn `/Admin`, staff bị chặn module tài khoản; không lỗi BCrypt sau clone. |
| F03 | `features/gio-commission` | Giỏ Session chứa gói + tùy chọn, lấy giá hiện hành và tính tạm tính phía server, giữ giỏ khi đăng nhập | Giỏ 0,75 | Thêm / sửa tùy chọn / xóa / tạm tính đúng. Lựa chọn không thuộc gói bị từ chối. |
| F04 | `features/dat-commission` | Brief, tối đa 5 ảnh tham chiếu, transaction giữ slot, chống gửi lặp, báo giá đổi/hết slot; `DIEU_KHOAN` + seed, trang `/DieuKhoan.aspx`, bắt buộc đồng ý khi đặt; `LICH_SU_TRANG_THAI`, `TIEN_DO`; lịch sử, chi tiết đơn có stepper + dòng thời gian, hủy khi chưa cọc; hướng dẫn chuyển khoản | Đặt và xem đơn 0,75 (+ Điều khoản dự phòng) | Hai khách tranh slot cuối: chỉ một đơn thành công; không tích điều khoản thì không đặt được; chi tiết đơn demo có đủ bước và cập nhật. |
| F05 | `features/quan-tri-danh-muc-goi` | Module **Danh mục** và module **Gói commission** (chọn danh mục theo ID, ảnh portfolio, tùy chọn trong form gói), dashboard khung, sidebar | QT Danh mục 1,00 + QT Gói 1,00 + Bố cục QT 0,25 | Mỗi module đủ 4 thao tác danh sách/thêm/sửa/xóa. Tạo gói với danh mục hợp lệ và thấy gói vừa lưu trong danh sách. |
| F06 | `features/quan-tri-tai-khoan` | Module **Tài khoản**: CRUD, phân quyền, khóa/mở, bảo vệ admin cuối | QT Tài khoản 1,00 | Đủ 4 thao tác. |
| F07 | `features/quan-tri-don` | Module **Đơn commission**: danh sách/lọc, tạo hộ khách, sửa (chuyển trạng thái, xác nhận thanh toán, đăng/sửa/ẩn cập nhật tiến độ có ảnh WIP), lưu trữ đơn đã hủy | QT Đơn 1,00 | Đủ 4 thao tác; admin đăng cập nhật thì khách thấy ngay trong dòng thời gian, khách khác không xem được ảnh WIP. |
| F08 | `features/danh-gia` | Khách đánh giá từ đơn đã giao; module **Đánh giá**: danh sách, admin nhập, sửa/duyệt/ẩn, xóa mềm; seed đánh giá đã duyệt cho trang chủ/chi tiết | QT Đánh giá 1,00 (và dữ liệu cho trang chủ) | Có đơn demo `da_giao` hợp lệ để chạy kịch bản đánh giá trước F09. Đủ 4 thao tác quản trị. **Đến đây đủ 10 điểm.** |
| F09 | `features/ban-giao-dieu-khoan` | Khách duyệt phác thảo/yêu cầu sửa, file bàn giao tải khi đã thanh toán đủ; admin quản lý phiên bản điều khoản; liên hệ có lưu | Không có điểm riêng; module QT dự phòng (Điều khoản) | |
| F10 | `features/nghiem-thu` | SQL demo 3 vai trò + đơn ở nhiều trạng thái, `docs/demo-acceptance.md` với checklist đúng bảng mục 0, README hoàn chỉnh, **`docs/huong-dan-su-dung.md` bản đầy đủ** (mục 5.3) | Bảo vệ toàn bộ 10 điểm khi trình diễn | Mục 6 đạt. |

### 5.1 F03 — Giỏ commission (chi tiết triển khai)

Nhánh `features/gio-commission` tách từ `features/tai-khoan` vì giỏ cần đăng nhập/CSRF của F02 (F02 chưa vào `develop`). Lấy dòng điểm **Giỏ commission 0,75**.

**Dữ liệu**

| File | Nội dung |
| --- | --- |
| `database/007_gio_schema.sql` | Thêm `TUY_CHON.SoLuongToiDa int` (mặc định 1, ràng buộc 1–5). Chỉ khi cột vừa được thêm mới đặt `them-nhan-vat` = 3, nên chạy lại không ghi đè chỉnh sửa. Tạo kiểu bảng `dbo.DanhSachId (Id int PRIMARY KEY)`. |
| `database/008_gio_procedures.sql` | `sp_GioCommission_GiaHienHanh @GoiIds dbo.DanhSachId READONLY`: bảng 1 là gói đang công khai (tên, danh mục, giá, slot còn, ảnh đại diện); bảng 2 là tùy chọn đang hoạt động của các gói đó (`Id`, `GoiId`, tên, giá thêm, số lượng tối đa). |

**Giỏ trong Session** (`App_Code/GioCommission.cs`, khóa `NaSmith.Gio`)

- Mỗi dòng giỏ là một tác phẩm: mã dòng (GUID), `GoiId`, tên gói lúc thêm (chỉ để hiển thị khi gói bị gỡ) và từ điển `TuyChonId → số lượng`. **Không lưu giá trong Session.**
- Tối đa 6 dòng. Mỗi gói không được có nhiều dòng hơn số slot còn lại lúc thêm.
- Mỗi lần mở giỏ, server gọi `sp_GioCommission_GiaHienHanh`, tính `giá gói + Σ(giá thêm × số lượng)` bằng `decimal`. Tùy chọn đã ngừng bị bỏ khỏi dòng, số lượng vượt mức mới bị hạ xuống, kèm thông báo. Gói đã gỡ hoặc dòng vượt số slot còn lại vẫn hiện nhưng có nhãn và không tính vào tạm tính.
- Kiểm tra phía server cho thêm và sửa: mã gói đang công khai, mỗi trường `tc_<id>` phải là tùy chọn đang hoạt động **của đúng gói đó**, số lượng là số nguyên trong `0..SoLuongToiDa`. Trường lạ hoặc tùy chọn của gói khác → 400, không thay đổi giỏ.
- Đăng nhập giữ nguyên Session nên giữ nguyên giỏ; `DangNhap.aspx?tiep=gio` quay lại giỏ. Đăng xuất hủy Session nên giỏ được xóa trên máy dùng chung.

**Trang và thao tác**

| Thao tác | Nơi | Chi tiết |
| --- | --- | --- |
| Thêm | `ChiTietGoi.aspx` | Form tùy chọn (ô chọn khi tối đa 1, danh sách số lượng khi tối đa > 1), nút **Thêm vào giỏ**. Ẩn nút khi hết slot. Thêm xong chuyển sang giỏ (PRG). |
| Xem / tạm tính | `GioCommission.aspx` | Mỗi dòng: tranh toàn khung, danh mục, tên gói, giá gói, tùy chọn, thành tiền dòng. Cột tóm tắt: số tác phẩm, tổng giá gói, tổng tùy chọn, **tạm tính**. Giỏ trống có liên kết về bảng giá. |
| Sửa tùy chọn | `GioCommission.aspx` | Nút **Lưu tùy chọn** từng dòng. |
| Xóa | `GioCommission.aspx` | Nút **Xóa** từng dòng và **Xóa toàn bộ giỏ**. |
| Đếm giỏ | `Site.master` | Liên kết **Giỏ (n)** trên thanh điều hướng. |

Mọi POST đi qua `TrangCoCsrf` (`TrangCatalog` kế thừa lớp này từ F03). Sau thao tác thành công chuyển hướng với `?tb=them|luu|xoa|trong`; thông báo là chuỗi cố định, không phản chiếu dữ liệu nhập. F04 thêm nút **Gửi yêu cầu** vào cột tóm tắt.

**Class móc nối cho Codex định kiểu** (markup đã có, CSS chưa có): `nav-cart`, `nav-cart-count`, `option-form`, `option-choice`, `option-choice-price`, `add-to-cart`, `flash`, `flash-success`, `flash-error`, `cart-header`, `cart-layout`, `cart-lines`, `cart-line`, `cart-line-unavailable`, `cart-line-art`, `cart-line-body`, `cart-line-category`, `cart-line-base`, `cart-options`, `cart-line-total`, `cart-line-actions`, `cart-line-warning`, `button-danger`, `cart-summary`, `cart-summary-list`, `cart-summary-total`, `cart-summary-note`, `cart-empty`.

**Nghiệm thu F03**

1. Thêm hai cấu hình khác nhau của cùng một gói: giỏ có hai dòng, tạm tính bằng tổng tay.
2. Đổi số nhân vật thêm và bỏ một tùy chọn, **Lưu tùy chọn**: thành tiền và tạm tính đổi đúng.
3. Gửi tay một `tc_<id>` của gói khác hoặc số lượng vượt mức: 400, giỏ không đổi. POST thiếu CSRF: 403.
4. Đổi giá gói trong database rồi mở lại giỏ: giỏ hiện giá mới.
5. Đăng nhập khi giỏ có hàng: giỏ còn nguyên. Đăng xuất: giỏ trống.
6. Xóa từng dòng và xóa toàn bộ: hiện trạng thái giỏ trống.

### 5.2 F04 — Gửi yêu cầu và theo dõi đơn (chi tiết triển khai)

Nhánh `features/dat-commission` tách từ `features/gio-commission` (F03 chưa vào `develop`). Lấy dòng điểm **Module khách 4 — Gửi yêu cầu + xem đơn của tôi 0,75**, đồng thời làm sẵn **Điều khoản dịch vụ** làm module khách dự phòng. Theo mục 7, dùng giá trị mặc định: cọc 50% (làm tròn lên đến đồng), 2 lượt sửa mỗi đơn, thanh toán chuyển khoản do admin xác nhận, chỉ theo dõi trên web.

**Mô hình đơn**: một lần **Gửi yêu cầu** tạo **một** đơn `NS000001` chứa mọi tác phẩm đang tính tiền trong giỏ (giống `DON_HANG` + chi tiết của PetDream), dùng **một** brief, tối đa 5 ảnh tham chiếu và một luồng trạng thái (mục 2). Mỗi tác phẩm giữ một slot của gói tương ứng. Slot bị chiếm khi đơn ở `cho_xac_nhan` … `cho_thanh_toan`. Slot được trả khi đơn chuyển sang `tu_choi`, `da_huy` hoặc `da_giao`. Giá gói và giá tùy chọn được **chụp lại** vào chi tiết đơn lúc đặt. Đổi giá sau đó không làm đổi đơn cũ.

**Dữ liệu**

| File | Nội dung |
| --- | --- |
| `database/009_don_schema.sql` | Các bảng `DIEU_KHOAN` (Id, PhienBan nvarchar(20) duy nhất, TieuDe, NgayHieuLuc date, TrangThai `nhap`/`ap_dung`/`luu_tru`, NgayTao; chỉ mục lọc duy nhất bảo đảm chỉ một bản `ap_dung`), `DIEU_KHOAN_MUC` (DieuKhoanId, ThuTu, TieuDe, NoiDung văn bản thuần), `DON_COMMISSION` (Id, `Ma` tính từ Id dạng `NS` + 6 chữ số, persisted, duy nhất; TaiKhoanId; MaYeuCau uniqueidentifier, duy nhất theo `(TaiKhoanId, MaYeuCau)`; TrangThai có CHECK đủ 9 giá trị ở mục 2; TieuDe nvarchar(120); Brief nvarchar(4000); LienHeThem nvarchar(200) null; HanMongMuon date null; TongTien, TienCoc decimal(18,0); SoLuotSuaCon int mặc định 2; DieuKhoanId; NgayDongY; NgayTao; NgayCapNhat; KhachXemLuc null; PhienBan int ≥ 1; LuuTru bit mặc định 0 cho F07), `CHI_TIET_DON` (DonId, STT, GoiId, TenGoi và TenDanhMuc chụp lại, GiaGoi, ThanhTien), `CHI_TIET_TUY_CHON` (ChiTietId, TuyChonId, TenTuyChon chụp lại, GiaThem, SoLuong), `ANH_THAM_CHIEU` (DonId, TenTep GUID duy nhất, TenGoc, LoaiNoiDung, KichThuoc, ThuTu), `LICH_SU_TRANG_THAI` (DonId, TrangThaiCu null, TrangThaiMoi, NguoiDoiId null, GhiChu null, ThoiDiem), `TIEN_DO` (DonId, TieuDe, GhiChu, TenTepAnh null, NguoiDangId, ThoiDiem, HienThi bit, NgaySua null), `THANH_TOAN` (DonId, Loai `coc`/`con_lai`, SoTien, MaChuyenKhoan, NguoiXacNhanId, ThoiDiem; F07 mới ghi, F04 chỉ đọc để hiện số đã trả). Kiểu bảng `dbo.DongDatDon (STT, GoiId)`, `dbo.TuyChonDatDon (STT, TuyChonId, SoLuong)`, `dbo.AnhDatDon (ThuTu, TenTep, TenGoc, LoaiNoiDung, KichThuoc)`. Mọi khóa ngoại và CHECK có tên; chạy lại an toàn. |
| `database/010_dieu_khoan_seed.sql` | Phiên bản `1.0` đang áp dụng, 8 mục: phạm vi dịch vụ, quy trình và thời gian, đặt cọc và thanh toán, số lượt sửa, hủy và hoàn cọc, quyền sử dụng (cá nhân / thương mại), nội dung từ chối nhận vẽ, bảo mật thông tin. Ghi rõ đây là nội dung mẫu cho đồ án. Chỉ chèn khi chưa có phiên bản `1.0`. |
| `database/011_don_procedures.sql` | `sp_DieuKhoan_Lay @Id int = NULL` (NULL lấy bản đang áp dụng; có Id chỉ trả bản `ap_dung`/`luu_tru`, không lộ bản nháp). `sp_DonCommission_Tao` (mô tả bên dưới). `sp_DonCommission_DanhSachCuaToi @TaiKhoanId, @Trang, @KichThuoc` (mã, ngày, số tác phẩm, tổng, trạng thái, cờ `CoCapNhatMoi` = có `TIEN_DO` hiển thị sau `KhachXemLuc`, tổng số đơn). `sp_DonCommission_ChiTietCuaToi @TaiKhoanId, @Ma` (đơn, dòng, tùy chọn, ảnh tham chiếu, lịch sử, tiến độ đang hiển thị, tổng đã thanh toán; không phải chủ đơn → không trả dòng nào) và cập nhật `KhachXemLuc`. `sp_DonCommission_KhachHuy @TaiKhoanId, @Ma, @PhienBan`. `sp_AnhThamChieu_Lay @Id, @TaiKhoanId, @LaQuanTri` (chỉ trả tệp khi là chủ đơn hoặc admin/staff). |
| `database/demo/002_don_demo.sql` | Chạy sau `001_tai_khoan_demo.sql`. Tạo cho `demo-khach@nasmith.test` **9 đơn, mỗi trạng thái một đơn**, dùng `MaYeuCau` GUID cố định để chạy lại không trùng. Mỗi đơn có lịch sử trạng thái lùi ngày hợp lý từ `cho_xac_nhan` tới trạng thái hiện tại (người đổi là `demo-admin`). Đơn `dang_phac_thao` có 3 cập nhật `TIEN_DO`, các đơn từ `cho_duyet_phac_thao` trở đi có 1–2 cập nhật. Đơn đã qua bước cọc có dòng `THANH_TOAN` cọc; đơn `da_giao` có thêm dòng còn lại (dùng cho F08). Chỉ cộng `SoSlotDangDung` cho đơn mới chèn ở trạng thái chiếm slot, và báo lỗi rõ nếu gói hết slot thay vì vượt `SoSlot`. Không có ảnh tham chiếu/WIP trong demo (thư mục tải lên không commit). |

**`sp_DonCommission_Tao`** — tham số: `@TaiKhoanId`, `@MaYeuCau`, `@TieuDe`, `@Brief`, `@LienHeThem`, `@HanMongMuon`, `@DieuKhoanId`, `@DongY bit`, `@TongDaXem decimal(18,0)`, `@Dong dbo.DongDatDon`, `@TuyChon dbo.TuyChonDatDon`, `@Anh dbo.AnhDatDon`. Trong **một giao dịch** (`SET XACT_ABORT ON`):

1. Nếu `(TaiKhoanId, MaYeuCau)` đã có đơn → trả về đơn đó, không tạo thêm (**chống gửi lặp**: bấm hai lần, F5 sau POST, hai tab).
2. Tài khoản phải đang hoạt động và có vai trò `khach`. `@DongY = 1` và `@DieuKhoanId` phải là bản đang `ap_dung`, nếu không → `THROW 52003`.
3. Khóa các gói liên quan bằng `UPDLOCK, HOLDLOCK` theo thứ tự Id. Gói phải đang công khai. Số dòng của mỗi gói phải ≤ `SoSlot - SoSlotDangDung`, nếu không → `THROW 52001` (**hai khách tranh slot cuối: người sau nhận lỗi hết slot**).
4. Mọi tùy chọn phải đang hoạt động, thuộc đúng gói của dòng, số lượng trong `1..SoLuongToiDa`, nếu không → `THROW 52004`. Số dòng 1–6, số ảnh 0–5.
5. Tính lại tổng từ giá hiện hành. Khác `@TongDaXem` → `THROW 52002` (**báo giá đổi**).
6. Chèn đơn ở `cho_xac_nhan`, `TienCoc = CEILING(TongTien / 2)`, chi tiết, tùy chọn, ảnh, một dòng lịch sử `NULL → cho_xac_nhan`. Tăng `SoSlotDangDung`. Trả `Id`, `Ma`.

`sp_DonCommission_KhachHuy`: khóa đơn, kiểm tra chủ đơn (không phải → `THROW 52005`), `PhienBan` khớp và trạng thái là `cho_xac_nhan`/`cho_dat_coc` và chưa có thanh toán (không → `THROW 52006`). Chuyển `da_huy`, tăng `PhienBan`, trả slot từng gói, ghi lịch sử với người đổi là khách, trong cùng giao dịch.

**Ảnh tham chiếu**

- Tối đa 5 ảnh, chỉ JPEG/PNG, mỗi ảnh ≤ 5 MB, cạnh dài ≤ 6000 px. Kiểm tra chữ ký tệp, rồi mở bằng `System.Drawing` (`validateImageData: true`) và **mã hóa lại** sang cùng định dạng để bỏ metadata và nội dung lạ. Không tin phần mở rộng hay `ContentType` của trình duyệt.
- Lưu tại `App_Data/Uploads/tham-chieu/<GUID>.<jpg|png>` (đã nằm trong `.gitignore`). Nếu procedure lỗi thì xóa các tệp vừa ghi.
- Phục vụ qua `AnhThamChieu.ashx?id=<Id>`: chỉ chủ đơn hoặc admin/staff, còn lại trả 404. Gửi `Content-Type` theo định dạng đã lưu, `X-Content-Type-Options: nosniff`, `Cache-Control: private`.
- `Web.config`: `<location path="DatCommission.aspx">` nâng `maxRequestLength` lên 30 MB và `requestLimits maxAllowedContentLength` tương ứng; nơi khác giữ mặc định.

**Trang và thao tác**

| Trang | Quyền | Nội dung |
| --- | --- | --- |
| `DatCommission.aspx` | Đăng nhập, vai trò `khach` (admin/staff thấy thông báo không đặt được). Chưa đăng nhập → `DangNhap.aspx?tiep=dat`. Giỏ trống hoặc không còn dòng tính tiền → về giỏ. | Bố cục mục 1.4 dòng 2: trên desktop, cột tóm tắt (tranh nhỏ trên passe-partout, tên gói, tùy chọn, tổng, cọc 50%) và 4 bước đặt tranh nằm cạnh form. Trên điện thoại xếp thành một cột. Form gồm: Tiêu đề yêu cầu (bắt buộc, ≤ 120), Brief (bắt buộc, 30–4000 ký tự, có bộ đếm), Hạn mong muốn (tùy chọn, ≥ hôm nay + 7 ngày), Liên hệ thêm (tùy chọn, ≤ 200), ảnh tham chiếu (`multiple`, hiện xem trước bằng JS nếu có), ô **Tôi đã đọc và đồng ý Điều khoản dịch vụ** có liên kết đến đúng phiên bản, nút **Gửi yêu cầu**. Lỗi hiện dưới từng ô kèm chữ. Khi lỗi, giữ lại chữ đã nhập và nhắc chọn lại ảnh. Trường ẩn: `ma_yeu_cau` (GUID giữ trong Session `NaSmith.DatDon`, đổi sau khi đặt thành công), `tong_da_xem`, `dieu_khoan_id`. JS vô hiệu nút sau lần bấm đầu (máy chủ vẫn là lớp chặn chính). |
| sau khi gửi | | Thành công: xóa giỏ, chuyển đến `ChiTietDon.aspx?ma=NS…&tb=da_gui`. `52001`/`52002`: giữ giỏ, chuyển về `GioCommission.aspx?tb=het_slot|gia_doi`. Giỏ hiện thông báo cố định tương ứng. `52003`: hiện lại form với thông báo điều khoản vừa cập nhật. |
| `DonCuaToi.aspx` | Đăng nhập | Bảng/thẻ đơn mới nhất trước: mã, ngày đặt, số tác phẩm, tổng, nhãn trạng thái (chữ + màu), nhãn **Có cập nhật mới**. Phân trang 10 đơn. Chưa có đơn: thông báo kèm liên kết bảng giá. |
| `ChiTietDon.aspx?ma=` | Chủ đơn; đơn của người khác hoặc mã sai → 404 | Thanh bước 7 giai đoạn chính (`cho_xac_nhan` → `da_giao`). Bước đã qua có ngày giờ từ lịch sử, bước hiện tại tô màu. Với `tu_choi`/`da_huy`, hiện dải trạng thái kết thúc kèm ngày. Bên dưới là **dòng thời gian tiến độ** (mới nhất trước: tiêu đề, ghi chú, ảnh WIP nếu có, thời điểm), các tác phẩm và tùy chọn theo giá đã chụp, brief, ảnh tham chiếu (thu nhỏ, mở toàn khung), tiền (tổng, cọc, đã thanh toán, còn lại), số lượt sửa còn, liên kết phiên bản điều khoản đã đồng ý. **Hướng dẫn chuyển khoản** hiện ở `cho_dat_coc` (số tiền cọc) và `cho_thanh_toan` (số còn lại), nội dung chuyển khoản `NS000001 COC` hoặc `NS000001 CONLAI`. Thông tin ngân hàng lấy từ `appSettings` (`NaSmith.NganHang`, `NaSmith.SoTaiKhoan`, `NaSmith.ChuTaiKhoan`), giá trị mẫu ghi rõ là dữ liệu demo. Nút **Hủy đơn** (POST, CSRF, gửi kèm `PhienBan`) chỉ hiện khi được phép, có bước xác nhận. |
| `DieuKhoan.aspx[?id=]` | Công khai | Bản đang áp dụng (hoặc bản cũ theo `id`): phiên bản, ngày hiệu lực, mục lục và các mục. Nội dung HTML-encode, xuống dòng thành đoạn. |
| `AnhThamChieu.ashx` | Như trên | |

**Chỗ nối với trang cũ**: `GioCommission.aspx` thêm nút chính **Gửi yêu cầu** trong cột tóm tắt (ẩn khi không có dòng tính tiền) và hai thông báo `het_slot`, `gia_doi`. `Site.master` thêm **Đơn của tôi** khi đã đăng nhập và liên kết **Điều khoản dịch vụ** ở footer. `ChiTietGoi.aspx` thêm liên kết điều khoản gần giá. `DangNhap.aspx` nhận `tiep=dat` và `tiep=don`. `nap-database.ps1` in thêm số đơn và số phiên bản điều khoản. README bổ sung bước demo đơn.

Mọi POST đi qua `TrangCoCsrf`. Thông báo là chuỗi cố định, không phản chiếu dữ liệu nhập. Truy vấn bằng stored procedure có tham số. Giao diện theo mục 1.5: tím chỉ cho thao tác, trạng thái luôn có chữ, số tiền tabular căn phải, ảnh `contain` trên passe-partout.

**Nghiệm thu F04**

1. Giỏ có 2 tác phẩm → **Gửi yêu cầu** với brief và 2 ảnh: tạo một đơn `NS…` ở `cho_xac_nhan`, giỏ trống, `SoSlotDangDung` của từng gói tăng đúng, chi tiết đơn hiện đủ ảnh và giá đã chụp.
2. Không tích điều khoản (kể cả gửi tay `dong_y` rỗng): không tạo đơn. Gửi tay `dieu_khoan_id` cũ: báo điều khoản đã cập nhật.
3. Một gói còn 1 slot, hai khách gửi cùng lúc (hai phiên): chỉ một đơn thành công, người còn lại về giỏ với thông báo hết slot; `SoSlotDangDung` không vượt `SoSlot`.
4. Đổi giá gói sau khi mở form rồi gửi: không tạo đơn, về giỏ với thông báo giá đổi và giá mới.
5. Bấm gửi hai lần / F5 sau khi gửi: chỉ một đơn.
6. Tải lên tệp `.exe` đổi tên `.jpg`, ảnh > 5 MB, 6 ảnh: bị từ chối, không tạo đơn và không để lại tệp.
7. Khách B mở `ChiTietDon.aspx?ma=` hoặc `AnhThamChieu.ashx?id=` của khách A: 404. POST thiếu CSRF: 403.
8. Hủy đơn ở `cho_xac_nhan`: chuyển `da_huy`, slot được trả, lịch sử có dòng hủy. Đơn `dang_phac_thao` không có nút hủy, gửi tay thì bị từ chối.
9. Sau `nap-database.cmd -Demo`: `demo-khach` có 9 đơn, đủ mọi trạng thái; đơn `dang_phac_thao` có thanh bước và 3 cập nhật tiến độ; chạy lại lần hai không trùng dữ liệu và không đổi slot.
10. 1440, 768 và 390 px: không cuộn ngang. Thanh bước đọc được trên điện thoại (dọc hoặc cuộn trong khung riêng). Tab qua form thấy rõ focus.

### 5.3 Mốc demo cho khách và hướng dẫn sử dụng (yêu cầu của khách, 2026-12-03)

Khách được xem bản chạy thật ở ba mốc, không phải đợi xong F10. Mỗi mốc chỉ demo phần đã nghiệm thu và đã commit. Trước buổi demo, chạy lại `nap-database.cmd -Demo` trên máy sạch theo đúng hướng dẫn của mốc đó.

| Mốc | Sau feature | Khách xem được | Dòng điểm đã có | Mục đích buổi demo |
| --- | --- | --- | --- | --- |
| **Demo 1 — Giao diện khách** | F04 | Trang chủ triển lãm, bảng giá, chi tiết gói, giỏ, đăng ký/đăng nhập, gửi yêu cầu kèm ảnh tham chiếu, đơn của tôi có thanh bước và dòng thời gian (dữ liệu demo 9 đơn), điều khoản. Quản trị mới có đăng nhập và trang khung. | Toàn bộ 4 điểm giao diện khách, đăng nhập 0,5, phân quyền 0,25 | Khách duyệt bố cục, màu, nội dung mẫu và câu chữ điều khoản **trước khi** làm quản trị, để chỉnh giao diện còn rẻ. |
| **Demo 2 — Quản trị danh mục và gói** | F05 | Dashboard, sidebar, CRUD danh mục và gói (mô tả soạn bằng FreeTextBox, ảnh portfolio, tùy chọn). Thay đổi trong quản trị hiện ngay ở trang khách. | + 2,25 điểm quản trị | Khách tự thêm/sửa một gói của mình, góp ý luồng quản trị. |
| **Demo 3 — Bản đủ điểm** | F08 | Thêm quản trị tài khoản, đơn (chuyển trạng thái, xác nhận thanh toán, đăng tiến độ có ảnh WIP), đánh giá. Đi hết vòng đời một đơn từ khách gửi đến đánh giá. | Đủ 10 điểm | Khách nghiệm thu nghiệp vụ. Góp ý sau mốc này chỉ còn sửa nhỏ và F09–F10. |

Góp ý của khách sau mỗi buổi được ghi vào plan dưới mục "yêu cầu của khách, ngày …" và xếp vào feature kế tiếp, không sửa thẳng trên nhánh đã nghiệm thu.

**Hướng dẫn chi tiết cho khách** — `docs/huong-dan-su-dung.md` (nằm ngoài `docs/plans` để đi theo bản phát hành lên `main`). Viết cho người không làm lập trình: câu ngắn, từng bước đánh số, mỗi bước có ảnh chụp màn hình (`docs/huong-dan/anh/*.png`, chụp ở 1440 px, che email thật nếu có). Bắt đầu từ Demo 1 và **cập nhật ở mỗi mốc demo**; F10 hoàn thiện và soát lại toàn bộ trên một máy Windows sạch.

1. **Chuẩn bị máy**: Windows 10/11; Visual Studio 2022 trở lên với workload *ASP.NET and web development* (gồm .NET Framework 4.8, IIS Express, SQL Server Express LocalDB); SQL Server Command Line Utilities (`sqlcmd`). Cách kiểm tra từng thứ đã có (`SqlLocalDB info`, `sqlcmd -?`) và chỗ tải chính thức nếu thiếu.
2. **Lấy mã nguồn**: clone bằng Git hoặc tải ZIP từ GitHub và giải nén vào đường dẫn không quá sâu. Không cần NuGet: BCrypt, SqlDataAccess và FreeTextBox đã có trong `Bin` (`lib/README.md`).
3. **Nạp database**: nhấp đúp `database\nap-database.cmd`, đọc kết quả cuối (số danh mục, gói, ảnh, điều khoản, đơn). Bảng lỗi thường gặp và cách sửa: thiếu `sqlcmd`, LocalDB chưa khởi động, chạy lại lần hai.
4. **Chạy website**: mở `CommissionNaSmith.sln`, chuột phải `Default.aspx` → **View in Browser** (hoặc Ctrl+F5), địa chỉ `http://localhost:8088/`. Xử lý cổng 8088 đang bận.
5. **Tài khoản demo**: chạy `nap-database.cmd -Demo` là có sẵn ba tài khoản `demo-khach`, `demo-staff`, `demo-admin` @nasmith.test với mật khẩu mặc định chung `nasmith-demo` và đơn mẫu. Bảng tài khoản (email, số điện thoại, vai trò, mật khẩu) in rõ trong hướng dẫn và README. Ghi rõ đây là dữ liệu thử chỉ dùng trên máy cục bộ.
6. **Dùng phía khách**: xem trang chủ và bảng giá (lọc, sắp xếp, phân trang) → chi tiết gói → chọn tùy chọn, thêm vào giỏ → sửa/xóa trong giỏ → gửi yêu cầu (brief, ảnh tham chiếu, đồng ý điều khoản) → đơn của tôi, đọc thanh bước, dòng thời gian, hướng dẫn chuyển khoản, hủy đơn.
7. **Dùng phía quản trị** (thêm dần theo mốc 2 và 3): đăng nhập admin/staff, quyền của từng vai trò, từng module với bốn thao tác danh sách / thêm / sửa / xóa, chuyển trạng thái đơn, đăng cập nhật tiến độ, xác nhận thanh toán, duyệt đánh giá.
8. **Câu hỏi thường gặp và khắc phục sự cố**: quên mật khẩu tài khoản demo (đăng ký lại), làm sạch dữ liệu thử, ảnh tải lên nằm ở `App_Data/Uploads` và không đi theo Git, giới hạn ảnh tham chiếu (5 ảnh, JPEG/PNG, 5 MB).
9. **Đối chiếu bảng chấm**: bảng ngắn chỉ trang nào ứng với dòng điểm nào ở mục 0, trỏ sang `docs/demo-acceptance.md` để đi từng bước khi trình diễn.

Nghiệm thu hướng dẫn: một người chưa từng mở dự án làm theo từ bước 1 đến bước 6 trên máy sạch mà không cần hỏi thêm; mọi ảnh chụp khớp giao diện hiện tại.

### 5.4 F05 — Quản trị danh mục và gói commission (chi tiết triển khai)

Nhánh `features/quan-tri-danh-muc-goi` tách từ `features/dat-commission`. Lấy các dòng điểm **QT Danh mục 1,00 + QT Gói commission 1,00 + Bố cục và màu sắc quản trị 0,25**, đồng thời làm rõ **Phân quyền 0,25** (staff không sửa giá). Đây là mốc **Demo 2** (mục 5.3). Áp dụng mẫu LTWEB ở mục 1.3: `GridView` có `DataKeyNames`, `DropDownList` danh mục hiển thị tên và dùng ID làm giá trị, nạp trong `!IsPostBack`, kiểm tra lại ID danh mục phía server khi lưu.

**Phân quyền** (kiểm tra ở trang **và** trong procedure qua tham số `@NguoiThucHienId`, procedure tự đọc vai trò từ `TAI_KHOAN`):

| Thao tác | admin | staff |
| --- | --- | --- |
| Danh mục: danh sách / thêm / sửa / xóa mềm | Có | Có |
| Gói: danh sách, sửa mô tả, ảnh, tùy chọn (trừ giá), slot, nổi bật, hiển thị | Có | Có |
| Gói: thêm mới, đổi `Gia`, đổi `GiaThem` của tùy chọn, thêm tùy chọn có giá, xóa mềm gói | Có | **Không**. Ô giá chỉ đọc trên form; nếu gửi tay giá khác thì procedure ném lỗi, trang trả 403 và không lưu gì. |

**Dữ liệu**

| File | Nội dung |
| --- | --- |
| `database/012_quan_tri_catalog_schema.sql` | `GOI_COMMISSION.MoTa` nới thành `nvarchar(4000)` vì giờ chứa HTML đã lọc. Thêm `PhienBan int NOT NULL DEFAULT 1` và `NgayCapNhat` cho `DANH_MUC` và `GOI_COMMISSION` (khóa lạc quan khi sửa). Thêm `ANH_PORTFOLIO.TaiLen bit DEFAULT 0` để phân biệt ảnh seed (tệp đã commit) với ảnh quản trị tải lên. Thêm kiểu bảng `dbo.TuyChonQuanTri (Id int NULL, Ma, Ten, GiaThem, SoLuongToiDa, ThuTu, HoatDong)` và `dbo.AnhQuanTri (Id int NULL, TenTep, MoTaAnh, TacGia, ThuTu)` nếu cần. Chạy lại an toàn. |
| `database/013_quan_tri_catalog_procedures.sql` | `sp_QT_DanhMuc_DanhSach` (tìm theo tên, lọc hoạt động, kèm số gói), `sp_QT_DanhMuc_Lay`, `sp_QT_DanhMuc_Luu` (thêm khi Id NULL, sửa khi có Id + `PhienBan`; `Ma` duy nhất), `sp_QT_DanhMuc_Xoa` (xóa mềm; từ chối khi còn gói chưa xóa, báo số gói). `sp_QT_Goi_DanhSach` (tìm tên/mã, lọc danh mục, lọc trạng thái hiển thị/ẩn/hết slot, sắp xếp, phân trang 10, kèm ảnh đại diện, slot còn), `sp_QT_Goi_Lay` (gói + tùy chọn + ảnh), `sp_QT_Goi_Luu` (một giao dịch: gói, danh sách tùy chọn qua TVP gồm thêm/sửa/ngừng, danh sách ảnh gồm thứ tự/mô tả/xóa; kiểm tra danh mục còn hoạt động; `SoSlot` ≥ `SoSlotDangDung`; staff đổi giá → lỗi; `PhienBan` lệch → lỗi; trả về tên tệp ảnh đã gỡ để xóa tệp tải lên), `sp_QT_Goi_Xoa` (xóa mềm, admin; gói còn đơn đang mở vẫn xóa được vì đơn đã chụp giá, nhưng báo số đơn đang mở trong thông báo xác nhận), `sp_QT_TongQuan` (số danh mục, gói đang hiển thị, slot còn, đơn `cho_xac_nhan`, đơn đang vẽ, 5 đơn mới nhất). Mã lỗi `53001`–`53009`, mỗi mã một thông báo tiếng Việt cố định. |

**Tài khoản demo mặc định (yêu cầu của khách, 2026-12-03).** Khách không phải tự đăng ký tài khoản demo. `database/demo/001_tai_khoan_demo.sql` tự tạo `demo-khach` (0900000001, khach), `demo-staff` (0900000002, staff), `demo-admin` (0900000003, admin) @nasmith.test nếu chưa có, cùng mật khẩu mặc định **`nasmith-demo`** (đủ 12 ký tự theo quy tắc F02). Hash BCrypt Enhanced cost 11 của mật khẩu này được tính sẵn bằng chính `Bin/BCrypt-Net-Next.dll` và ghi thẳng vào script. Mỗi lần chạy `-Demo`: tạo tài khoản còn thiếu; với tài khoản demo đã có, đặt lại vai trò và mật khẩu mặc định, chỉ tăng `PhienBanXacThuc` khi thực sự thay đổi. Chỉ đụng tới đúng ba email này. Tài khoản và mật khẩu demo **chỉ ghi trong README và `docs/huong-dan-su-dung.md`**, không hiện trên giao diện website (khách yêu cầu, 2026-12-03: trang đăng nhập không được lộ tài khoản demo).

**Mô tả gói bằng FreeTextBox 3.1.6** (`lib/README.md`)

- Chỉ ô **Mô tả** trong `Admin/GoiSua.aspx` dùng `FTB:FreeTextBox`, `ValidateRequestMode="Disabled"` trên riêng control này. Thanh công cụ: `Bold,Italic,Underline|BulletedList,NumberedList|CreateLink,Unlink|RemoveFormat|Undo,Redo`. Không bật HTML mode, không bật image gallery.
- Chuyển từ GemWorld (cùng chủ dự án, `F:\Process in University\Project\gemworld\src\GemWorld.Web`): `App_Code/HtmlAnToan.cs` (lọc HTML theo danh sách cho phép: `p, br, strong, b, em, i, u, ul, ol, li, a[href http/https/mailto, rel="noopener nofollow"]`), `App_Code/TrinhSoanThao.cs` (đánh dấu lại trình duyệt để FTB 2006 hiện thanh công cụ trên Chrome/Edge), `Scripts/ftb-tuong-thich.js`. Đổi tên/không gian cho khớp NaSmith, giữ nguyên logic đã kiểm chứng.
- Lọc khi **lưu** và khi **hiển thị** ở `ChiTietGoi.aspx`. Mô tả seed hiện là văn bản thuần: khi hiển thị, chuỗi không có thẻ được encode và tách đoạn theo dòng trống. Mô tả rỗng sau khi lọc → lỗi "Nhập mô tả". Giới hạn 4000 ký tự sau khi lọc.

**Ảnh portfolio tải lên**

- Tối đa 6 ảnh mỗi gói, JPEG/PNG ≤ 5 MB, cạnh dài ≤ 6000 px. Dùng lại `XuLyAnhDon` để kiểm tra chữ ký và mã hóa lại, thu về cạnh dài tối đa 1600 px, lưu JPEG, **đóng dấu "Ảnh mẫu · NaSmith"** như ảnh seed.
- Lưu ở `Images/portfolio/tai-len/<GUID>.jpg` (thêm vào `.gitignore`), phục vụ tĩnh như ảnh seed. `HienThiGoi.Anh` nhận cả tên seed và tên GUID (GUID → thư mục `tai-len/`). Bắt buộc **Mô tả ảnh** (alt), tác giả mặc định "NaSmith".
- Gỡ ảnh tải lên thì xóa tệp sau khi giao dịch thành công; gỡ ảnh seed chỉ xóa dòng, không xóa tệp đã commit.

**Trang**

| Trang | Nội dung |
| --- | --- |
| `Admin/Admin.master` | Sidebar theo mục 1.5: wordmark, nhóm **Tổng quan / Danh mục / Gói commission**, nhóm tài khoản (Hồ sơ, Xem website, Đăng xuất), tên và vai trò người dùng. Mục hiện tại `aria-current`. Thêm module F06–F08 sau, không hiện mục chưa làm. Trên 390 px sidebar thành thanh điều hướng trên cùng, cuộn ngang trong khung riêng. Master có code-behind để đặt `aria-current` và tên người dùng. |
| `Admin/Default.aspx` | Dashboard: 4 ô số liệu (gói đang nhận, tổng slot còn, đơn chờ xác nhận, đơn đang vẽ) từ `sp_QT_TongQuan`, bảng 5 đơn mới nhất (mã, khách, trạng thái có chữ, tổng), lối tắt **Thêm gói** (chỉ admin) và **Thêm danh mục**. |
| `Admin/DanhMuc.aspx` | `GridView` (`DataKeyNames="Id"`): thứ tự, tên, mã, mô tả, số gói, trạng thái; ô tìm kiếm; nút **Thêm danh mục**; mỗi dòng **Sửa** và **Xóa** (POST, hỏi xác nhận, thông báo kết quả cố định qua `?tb=`). Danh sách trống có thông báo. |
| `Admin/DanhMucSua.aspx[?id=]` | Form thêm/sửa: tên (bắt buộc ≤ 100), mã (tự sinh từ tên bỏ dấu nếu để trống, chỉ `a-z0-9-`), mô tả (≤ 300), thứ tự, hoạt động. Lỗi dưới từng ô. Lưu xong về danh sách `?tb=luu`. |
| `Admin/Goi.aspx` | `GridView` phân trang: ảnh đại diện nhỏ trên passe-partout, tên + mã, danh mục, giá (tabular, căn phải), slot đang dùng/tổng, nổi bật, trạng thái; lọc danh mục (`DropDownList` theo ID), trạng thái, tìm kiếm; **Thêm gói** (admin); **Sửa**, **Xóa** (admin), **Xem trang khách**. |
| `Admin/GoiSua.aspx[?id=]` | Form chia nhóm: *Thông tin* (danh mục, tên, mã, tóm tắt ≤ 240, mô tả FreeTextBox), *Giá và slot* (giá, số slot, đang dùng chỉ đọc, nổi bật, hiển thị), *Tùy chọn* (bảng sửa trực tiếp: tên, giá thêm, số lượng tối đa 1–5, thứ tự, đang bán; thêm dòng; ngừng bán thay cho xóa cứng), *Ảnh portfolio* (lưới ảnh hiện có, sửa mô tả/thứ tự, tích gỡ; tải thêm ảnh). Một nút **Lưu gói** lưu tất cả trong một giao dịch. Staff thấy ô giá chỉ đọc và chú thích lý do. |

Mọi trang quản trị kế thừa `TrangCoCsrf` (form Web Forms dùng `ViewStateUserKey`), kiểm tra vai trò phía server, chuyển hướng sau POST thành công. Sửa đè do hai người cùng mở form (`PhienBan` lệch) → hiện thông báo "Dữ liệu vừa được người khác cập nhật, hãy tải lại", không ghi đè.

**Nghiệm thu F05**

1. Danh mục: thêm, sửa, xóa mềm một danh mục trống; xóa danh mục còn gói bị từ chối kèm số gói. Danh mục ẩn không còn ở bảng giá công khai.
2. Gói (admin): thêm gói mới với danh mục hợp lệ, 2 tùy chọn, 2 ảnh tải lên; gói hiện ngay trong danh sách quản trị, bảng giá, chi tiết gói (mô tả định dạng đậm/danh sách hiển thị đúng) và thêm vào giỏ được.
3. Sửa gói: đổi giá, ngừng một tùy chọn, gỡ một ảnh, đổi thứ tự ảnh. Giỏ đang có gói đó hiện giá mới và bỏ tùy chọn đã ngừng (đúng logic F03). `SoSlot` nhỏ hơn số slot đang dùng bị từ chối.
4. Xóa mềm gói: biến mất khỏi trang khách, đơn cũ vẫn xem được với giá đã chụp.
5. Staff: vào được danh mục và gói, không thấy nút thêm/xóa gói; gửi tay giá mới → 403, giá trong database không đổi. Khách vào `/Admin/*` bị chặn.
6. Mô tả chứa `<script>`, `<img onerror>`, `javascript:` link, `style` → bị lọc khi lưu và khi hiển thị. Thanh công cụ FreeTextBox hiện và dùng được trên Chrome/Edge.
7. Hai tab cùng sửa một gói: tab lưu sau nhận thông báo xung đột, dữ liệu tab trước giữ nguyên. POST thiếu CSRF → 403.
8. Toàn bộ truy cập dữ liệu đi qua `DAO_CoSo` → `SqlDataAccess`. 1440, 768, 390 px không cuộn ngang trang; bảng quản trị cuộn ngang trong khung riêng nếu chật.

### 5.5 F06 — Quản trị tài khoản (chi tiết triển khai)

Nhánh `features/quan-tri-tai-khoan` tách từ `features/quan-tri-danh-muc-goi`. Lấy dòng điểm **QT Tài khoản 1,00** và củng cố **Phân quyền 0,25** (staff bị chặn module tài khoản). Module chỉ dành cho **admin**.

**Chuẩn giao diện quản trị (yêu cầu của khách, 2026-12-03: "trang quản trị cũng không được làm xấu").** Áp cho F06 **và rà lại toàn bộ trang quản trị F05** (Tổng quan, Danh mục, Gói) để mọi trang cùng một hệ thống, theo mục 1.5:

1. **Đầu trang thống nhất**: tiêu đề serif bên trái, một dòng mô tả ngắn màu phụ bên dưới, nút thao tác chính (tím) căn phải cùng hàng tiêu đề; trên 390 px nút xuống dưới tiêu đề, rộng toàn cột.
2. **Thanh lọc một hàng** trên desktop: ô tìm kiếm rộng nhất, các bộ lọc thả xuống cùng chiều cao 44 px, nút **Lọc** phụ và liên kết **Xóa lọc**; hiện số kết quả ("12 tài khoản"). Trên điện thoại xếp 2 cột rồi 1 cột, không để nhãn bị bẻ dòng xấu.
3. **Bảng**: chữ 14–15 px, hàng cao tối thiểu 56 px, đường kẻ ngang mảnh, không kẻ dọc, đầu cột chữ hoa nhỏ giãn `.08em`, số căn phải tabular. **Không cột nào bị bẻ chữ từng từ** ("Hiển / thị"): đặt độ rộng tối thiểu hoặc `white-space: nowrap` cho cột trạng thái, ngày, giá, thao tác; cột tên được xuống dòng. Bảng rộng cuộn ngang trong khung riêng có bóng mờ báo còn nội dung, cột đầu dính trái nếu cần.
4. **Nhãn trạng thái** (badge) bo 999 px, nền nhạt + chữ đậm cùng tông (`--ok`, `--warn`, `--error`, trung tính), luôn có chữ. Vai trò cũng là badge trung tính.
5. **Thao tác dòng** gom ở cột cuối căn phải: liên kết chữ **Sửa**, nút phụ nhỏ, nút nguy hiểm chữ đỏ. Không dùng `window.confirm`; xóa/khóa đi qua **trang hoặc khối xác nhận** nêu rõ hậu quả, nút nguy hiểm và nút **Hủy**.
6. **Form** chia nhóm bằng tiêu đề nhỏ và đường kẻ, lưới 2 cột trên desktop (1 cột dưới 768 px), nhãn trên ô, gợi ý xám dưới ô, lỗi đỏ có chữ; thanh nút cuối form: **Lưu** (chính) + **Hủy** (phụ). Vùng nguy hiểm (xóa, khóa, đặt lại mật khẩu) tách riêng cuối trang, viền `--error` nhạt.
7. **Trạng thái rỗng** có câu giải thích và nút hành động; thông báo flash sau thao tác ở đầu nội dung, tự có `role="status"`.
8. **Sidebar** cố định trên desktop, mục hiện tại có vạch tím trái + chữ đậm; tên người dùng và vai trò ở đáy sidebar. Mục **Tài khoản** chỉ hiện với admin.
9. Kiểm tra bằng ảnh chụp ở **1440, 1024, 768, 390 px** cho từng trang quản trị; không cuộn ngang trang, không chữ chồng, không cột bẻ từng từ, các mép trái thẳng hàng.
10. **Không hiện tài khoản/mật khẩu demo ở bất kỳ trang nào** (chỉ ghi trong README và hướng dẫn).

**Quy tắc nghiệp vụ** (kiểm tra ở trang **và** trong procedure qua `@NguoiThucHienId`, procedure tự đọc vai trò):

- Chỉ admin đang hoạt động dùng được mọi thao tác. Staff/khách gọi procedure → lỗi; trang trả 403. `Admin/Web.config` thêm `location` cho `TaiKhoan*.aspx` chỉ cho `admin`.
- **Thêm**: họ tên, email, số điện thoại (chuẩn hóa và kiểm tra như `HoSoTaiKhoan`), vai trò, mật khẩu ban đầu + xác nhận (quy tắc F02, băm BCrypt Enhanced cost 11 ở C#). Email/SĐT trùng (kể cả tài khoản đã xóa mềm) → thông báo cụ thể.
- **Sửa**: họ tên, email, SĐT, vai trò, hoạt động. Đổi vai trò hoặc khóa → tăng `PhienBanXacThuc` (người đó bị đăng xuất ở yêu cầu kế tiếp). Khóa lạc quan theo `PhienBanXacThuc` hoặc cột `PhienBanHoSo` mới.
- **Đặt lại mật khẩu**: khối riêng trong trang sửa, mật khẩu mới + xác nhận, tăng `PhienBanXacThuc`.
- **Khóa/Mở**: đổi `HoatDong`, có bước xác nhận.
- **Xóa**: xóa mềm (`DaXoa = 1`, `HoatDong = 0`, tăng `PhienBanXacThuc`); từ chối khi khách còn đơn đang mở (`cho_xac_nhan` … `cho_thanh_toan`), báo số đơn và gợi ý khóa thay thế. Đơn cũ vẫn giữ tên khách.
- **Bảo vệ admin**: không tự khóa, tự xóa, tự hạ vai trò chính mình; không thao tác nào được làm số admin đang hoạt động về 0 (kiểm tra dưới khóa `UPDLOCK, HOLDLOCK`).
- Danh sách mặc định ẩn tài khoản đã xóa; bộ lọc trạng thái có **Đã xóa** để xem lại.

**Dữ liệu**

| File | Nội dung |
| --- | --- |
| `database/014_quan_tri_tai_khoan_schema.sql` | Cột `NgayCapNhat` (và `PhienBanHoSo` nếu dùng) cho `TAI_KHOAN`, chỉ mục tìm kiếm theo vai trò/trạng thái. Chạy lại an toàn. |
| `database/015_quan_tri_tai_khoan_procedures.sql` | `sp_QT_TaiKhoan_DanhSach` (tìm họ tên/email/SĐT, lọc vai trò, trạng thái hoạt động/khóa/đã xóa, sắp xếp, phân trang 10, kèm số đơn và số đơn đang mở), `sp_QT_TaiKhoan_Lay`, `sp_QT_TaiKhoan_Them`, `sp_QT_TaiKhoan_Sua`, `sp_QT_TaiKhoan_DatMatKhau`, `sp_QT_TaiKhoan_KhoaMo`, `sp_QT_TaiKhoan_Xoa`. Mã lỗi `55001`–`55009`, mỗi mã một thông báo tiếng Việt cố định. `sp_QT_TongQuan` thêm số tài khoản khách cho dashboard (chỉ hiện với admin). |
| `database/demo/003_tai_khoan_mau.sql` | 8 tài khoản khách mẫu tên tiếng Việt tự nhiên, email `@nasmith.test`, SĐT `09000000xx`, cùng hash mật khẩu demo; một tài khoản bị khóa, một nhân viên thứ hai, để danh sách có đủ trạng thái lúc chấm. Chạy lại không trùng, không đổi tài khoản thật. |

**Trang**

| Trang | Nội dung |
| --- | --- |
| `Admin/TaiKhoan.aspx` | Đầu trang + **Thêm tài khoản**; thanh lọc (tìm, vai trò, trạng thái, sắp xếp); bảng: họ tên (kèm "Bạn" với tài khoản đang đăng nhập), email, SĐT, vai trò, trạng thái, số đơn, ngày tạo, thao tác **Sửa / Khóa hoặc Mở / Xóa** (ẩn với chính mình và khi bị chặn). Phân trang. |
| `Admin/TaiKhoanSua.aspx[?id=]` | Thêm/sửa theo chuẩn form ở trên; nhóm *Thông tin*, *Vai trò và trạng thái*, (khi thêm) *Mật khẩu ban đầu*; khi sửa có thêm thẻ tóm tắt (ngày tạo, số đơn, đơn đang mở) và vùng nguy hiểm: *Đặt lại mật khẩu*, *Khóa/Mở*, *Xóa*. |
| `Admin/TaiKhoanXacNhan.aspx?id=&thaoTac=khoa|mo|xoa` | Trang xác nhận nêu tên tài khoản, hậu quả (bị đăng xuất, không đăng nhập được, đơn đang mở), nút nguy hiểm + **Hủy**. POST có CSRF. |

**Nghiệm thu F06**

1. Admin: thêm tài khoản khách mới → đăng nhập được bằng mật khẩu đã đặt; sửa họ tên/vai trò → hiện đúng trong danh sách; khóa → tài khoản đó đang đăng nhập bị đẩy ra và không đăng nhập lại được; mở → đăng nhập lại được; xóa mềm tài khoản không có đơn mở → biến mất khỏi danh sách mặc định, còn trong bộ lọc **Đã xóa**.
2. Xóa khách còn đơn đang mở → bị từ chối kèm số đơn. Email/SĐT trùng → thông báo đúng ô.
3. Admin không tự khóa/xóa/hạ vai trò mình; khi chỉ còn một admin hoạt động, mọi thao tác làm mất admin cuối đều bị từ chối (thử cả gọi procedure trực tiếp).
4. Staff mở `/Admin/TaiKhoan*.aspx` → 403, không thấy mục **Tài khoản** trong sidebar; gọi procedure với Id staff → lỗi. Khách vào `/Admin` bị chặn. POST thiếu CSRF → 403.
5. Đặt lại mật khẩu → mật khẩu cũ không còn dùng được, phiên cũ bị đăng xuất.
6. Giao diện: mọi trang quản trị (kể cả F05) đạt 10 điểm chuẩn ở trên; ảnh chụp 1440/1024/768/390 không lỗi bố cục.
7. Nạp lại `nap-database.cmd` và `-Demo` hai lần: không lỗi, không trùng, tài khoản mẫu đủ trạng thái.

---

## 6. Nghiệm thu

1. Clone mới trên máy khác: `nap-database.cmd`, mở solution, View in Browser. Website chạy ở `http://localhost:8088/` mà không vào NuGet Manager.
2. Chạy `nap-database.cmd` lần hai: không lỗi, không trùng seed, đơn đã có giữ nguyên.
3. Đi hết **từng dòng của bảng mục 0** theo `docs/demo-acceptance.md`: 5 trang/module khách, đăng nhập, phân quyền, 5 module quản trị × 4 thao tác, bố cục và màu sắc. Kiểm tra ở 390, 768 và 1440 px. Không dòng nào trống dữ liệu.
4. Bảo mật: khách A không tải được file hay ảnh tham chiếu của khách B; staff không vào trang tài khoản; file bàn giao không tải được trước khi thanh toán đủ; POST thiếu CSRF bị 403.
5. Giao diện theo mục 1.4. Kiểm tra nền trắng, điểm nhấn tím, hai nút trang chủ, các liên kết từ tranh sang gói, bộ lọc và lưới gói ở 390, 768 và 1440 px. Kiểm tra ghi công ảnh và thao tác bằng bàn phím. Khi các module tương ứng hoàn thành, kiểm tra thêm giá và điều khoản, form tài khoản và đặt tranh, cùng thông báo khi lọc ra danh sách trống, gói hết slot hoặc gửi form thiếu dữ liệu.

---

## 7. Cần chốt trước khi bắt đầu F01

1. **Sản phẩm**: chỉ commission theo yêu cầu (mặc định), hay thêm bán tranh có sẵn / bản in?
2. **Thanh toán**: chuyển khoản + admin xác nhận (mặc định), hay chỉ hiển thị "liên hệ để thanh toán"?
3. Tỷ lệ cọc (mặc định 50%) và số lượt sửa mặc định mỗi gói (mặc định 2).
4. Điều khoản dịch vụ: khách có sẵn nội dung không, hay dùng bản mẫu mình soạn rồi khách duyệt (mặc định)?
5. Theo dõi tiến độ: chỉ xem trên web (mặc định), hay cần báo qua email? Email cần SMTP và mật khẩu ứng dụng, phức tạp hơn khi chạy trên máy chấm.
