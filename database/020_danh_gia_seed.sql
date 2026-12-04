USE [CommissionNaSmith];
GO

SET XACT_ABORT ON;
BEGIN TRANSACTION;

DECLARE @Mau table (MaGoi varchar(60) PRIMARY KEY, Ten nvarchar(80), Sao tinyint, NoiDung nvarchar(1000), ThuTu int);
INSERT @Mau VALUES
    ('chan-dung-classic', N'Minh Anh', 5, N'Ánh mắt và nét mặt giữ đúng tính cách mình mô tả trong brief. Tông ấm lên rất đẹp khi dùng làm ảnh đại diện.', 12),
    ('ban-than-hoa-no', N'Thảo Vy', 5, N'Những bông hoa ôm lấy dáng nhân vật, còn phần thêu trên cổ áo vẫn đọc rõ. Mình thích bảng màu từ bản phác thảo đầu tiên.', 11),
    ('chibi-ban-dong-hanh', N'Gia Hân', 5, N'Nhân vật và bé thú đi cùng có hai biểu cảm rất riêng. Mình dùng được cả hình vuông lẫn ảnh cắt nhỏ.', 10),
    ('chan-dung-sac-lua', N'Hoàng Nam', 5, N'Hướng sáng rõ, phần tóc và khuyên tai nổi bật đúng chỗ mình muốn nhấn.', 9),
    ('chan-dung-huyen-ao', N'Nhật Linh', 4, N'Màu trầm hợp với nhân vật. Sau góp ý ở bản phác, vùng sáng quanh mắt vừa đủ dịu.', 8),
    ('ban-than-anh-den', N'Phương Mai', 5, N'Ánh đèn cam cho bức tranh cảm giác ấm dù phông nền tối. Tư thế tay cũng đúng với ảnh tham chiếu.', 7),
    ('toan-than-lu-hanh', N'Khánh Duy', 5, N'Túi hành lý, dây đeo và giày đều được giữ đúng thiết kế. Hình dáng nhân vật đọc rõ khi thu nhỏ.', 6),
    ('toan-than-steampunk', N'Thanh Trúc', 4, N'Áo khoác và phụ kiện bằng đồng lên chi tiết. Mình đã đề nghị chỉnh một chút màu kính ở bản phác.', 5),
    ('chibi-meo-nho', N'Hải Yến', 5, N'Dáng cuộn tròn và tai cụp đúng như bé mèo nhà mình. Tông màu nhẹ rất hợp để in sticker.', 4),
    ('chibi-rong-do', N'Tú Anh', 5, N'Bé rồng nhìn nghịch ngợm, còn đôi cánh nhỏ vẫn giữ được hình dáng trong thiết kế gốc.', 3),
    ('minh-hoa-pho-mua', N'Bảo Ngọc', 4, N'Phản chiếu dưới mặt đường tạo chiều sâu cho bìa truyện. Phần trên có đủ chỗ đặt nhan đề.', 2),
    ('minh-hoa-ho-mong', N'Quang Minh', 5, N'Chiếc thuyền nhỏ vẫn nổi bật giữa cảnh hồ rộng. Màu trời và mặt nước hợp với đoạn kết của truyện.', 1);

INSERT dbo.DANH_GIA (GoiId, TenHienThi, SoSao, NoiDung, Nguon, TrangThai, NgayTao, NgayCapNhat, DuyetLuc)
SELECT g.Id, m.Ten, m.Sao, m.NoiDung, 'mau', 'da_duyet', t.Ngay, t.Ngay, t.Ngay
FROM @Mau AS m
INNER JOIN dbo.GOI_COMMISSION AS g ON g.Ma = m.MaGoi
CROSS APPLY (VALUES (DATEADD(day, m.ThuTu, CONVERT(datetime2(7), '2026-11-01', 23)))) AS t(Ngay)
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.DANH_GIA AS d WITH (UPDLOCK, HOLDLOCK) WHERE d.GoiId = g.Id AND d.Nguon = 'mau');

COMMIT TRANSACTION;
GO
