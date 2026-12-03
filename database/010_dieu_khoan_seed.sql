USE [CommissionNaSmith];
GO

SET XACT_ABORT ON;
BEGIN TRANSACTION;

IF NOT EXISTS (SELECT 1 FROM dbo.DIEU_KHOAN WITH (UPDLOCK, HOLDLOCK) WHERE PhienBan = N'1.0')
BEGIN
    INSERT dbo.DIEU_KHOAN (PhienBan, TieuDe, NgayHieuLuc, TrangThai)
    SELECT N'1.0', N'Điều khoản dịch vụ', '20261202',
        CASE WHEN EXISTS (SELECT 1 FROM dbo.DIEU_KHOAN WITH (UPDLOCK, HOLDLOCK) WHERE TrangThai = 'ap_dung')
             THEN 'luu_tru' ELSE 'ap_dung' END;

    DECLARE @DieuKhoanId int = SCOPE_IDENTITY();
    INSERT dbo.DIEU_KHOAN_MUC (DieuKhoanId, ThuTu, TieuDe, NoiDung) VALUES
        (@DieuKhoanId, 1, N'Phạm vi dịch vụ', N'Đây là nội dung mẫu cho đồ án, không phải văn bản pháp lý. NaSmith nhận vẽ minh họa số theo brief đã thống nhất và giao tệp qua website.'),
        (@DieuKhoanId, 2, N'Quy trình và thời gian', N'Sau khi nhận yêu cầu, NaSmith xem brief, xác nhận phạm vi và trao đổi thời gian dự kiến. Khách theo dõi phác thảo và các mốc thực hiện trong Đơn của tôi.' + NCHAR(10) + N'Ngày mong muốn trong brief dùng để trao đổi lịch giao.'),
        (@DieuKhoanId, 3, N'Đặt cọc và thanh toán', N'Khách chuyển khoản cọc 50% tổng giá trị đơn (làm tròn lên đến đồng) sau khi đơn được xác nhận. Phần còn lại được thanh toán trước khi nhận tệp. NaSmith xác nhận các khoản trên website.'),
        (@DieuKhoanId, 4, N'Số lượt sửa', N'Mỗi đơn có hai lượt sửa ở giai đoạn duyệt phác thảo. Hãy tổng hợp các góp ý trong từng lượt. Thay đổi lớn sau khi đã duyệt cần được thỏa thuận riêng.'),
        (@DieuKhoanId, 5, N'Hủy và hoàn cọc', N'Khách có thể tự hủy khi đơn đang chờ xác nhận hoặc chờ đặt cọc và chưa có thanh toán. Sau khi đã cọc, hãy liên hệ NaSmith để trao đổi việc hủy và phần cọc có thể hoàn theo khối lượng đã thực hiện.'),
        (@DieuKhoanId, 6, N'Quyền sử dụng', N'Giá cơ bản áp dụng cho sử dụng cá nhân. Hãy nêu mục đích thương mại trong brief để hai bên thống nhất phạm vi và chi phí trước khi thực hiện.'),
        (@DieuKhoanId, 7, N'Nội dung từ chối nhận vẽ', N'NaSmith có thể từ chối brief vượt phạm vi chuyên môn, xâm phạm quyền của người khác hoặc chứa nội dung trái pháp luật.'),
        (@DieuKhoanId, 8, N'Bảo mật thông tin', N'Brief, ảnh tham chiếu, ảnh tiến độ và tệp bàn giao được dùng để thực hiện đơn. Chỉ người có quyền truy cập đơn mới xem được dữ liệu riêng tư tương ứng.');
END;

COMMIT TRANSACTION;
GO
