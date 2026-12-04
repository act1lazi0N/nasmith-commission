USE [CommissionNaSmith];
GO

SET NOCOUNT ON;
SET XACT_ABORT ON;
BEGIN TRANSACTION;

DECLARE @BayGio datetime2(7) = SYSUTCDATETIME();
INSERT dbo.LIEN_HE (MaGui, HoTen, Email, TieuDe, NoiDung, NgayTao, DocLuc)
SELECT m.MaGui, m.HoTen, m.Email, m.TieuDe, m.NoiDung, DATEADD(day, m.CachNgay, @BayGio),
    CASE WHEN m.DaDoc = 1 THEN DATEADD(day, m.CachNgay + 1, @BayGio) END
FROM (VALUES
    (CONVERT(uniqueidentifier, 'f1000000-0000-4000-8000-000000000001'), N'Nguyễn Minh Anh', N'minh-anh@nasmith.test',
     N'Hỏi về thời gian nhận commission', N'Mình muốn đặt tranh chân dung cho một nhân vật. Cho mình hỏi khung thời gian nhận đơn trong tháng này nhé.', -2, 0),
    (CONVERT(uniqueidentifier, 'f1000000-0000-4000-8000-000000000002'), N'Trần Gia Hân', N'gia-han@nasmith.test',
     N'Cách gửi ảnh tham chiếu', N'Mình có ảnh trang phục và màu sắc cho một gói chibi. Mình cần chuẩn bị ảnh ở định dạng nào?', -5, 1)
) AS m(MaGui, HoTen, Email, TieuDe, NoiDung, CachNgay, DaDoc)
WHERE NOT EXISTS (SELECT 1 FROM dbo.LIEN_HE WITH (UPDLOCK, HOLDLOCK) WHERE MaGui = m.MaGui);

COMMIT TRANSACTION;
GO
