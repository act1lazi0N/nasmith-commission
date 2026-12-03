USE [CommissionNaSmith];
GO

SET XACT_ABORT ON;
BEGIN TRANSACTION;

-- F05 cho phép đổi mã và gỡ ảnh seed. Chỉ nạp catalog mẫu một lần.
IF EXISTS (SELECT 1 FROM sys.extended_properties
    WHERE class = 0 AND name = N'NaSmith.CatalogSeeded')
BEGIN
    COMMIT TRANSACTION;
    RETURN;
END;

DECLARE @DanhMuc table (Ma varchar(40) PRIMARY KEY, Ten nvarchar(100), MoTa nvarchar(300), ThuTu int);
INSERT @DanhMuc VALUES
    ('chan-dung', N'Chân dung', N'Gương mặt, biểu cảm và phong thái riêng của nhân vật.', 1),
    ('ban-than', N'Bán thân', N'Từ thắt lưng trở lên, tập trung cử chỉ và trang phục.', 2),
    ('toan-than', N'Toàn thân', N'Tạo hình từ đầu đến chân, kèm chi tiết phụ kiện.', 3),
    ('chibi', N'Chibi', N'Tỷ lệ nhỏ gọn, biểu cảm sinh động và nét vẽ nhẹ.', 4),
    ('minh-hoa', N'Minh họa có nền', N'Bố cục có bối cảnh, phối màu và ánh sáng theo câu chuyện.', 5);

INSERT dbo.DANH_MUC (Ma, Ten, MoTa, ThuTu)
SELECT m.Ma, m.Ten, m.MoTa, m.ThuTu FROM @DanhMuc AS m
WHERE NOT EXISTS (SELECT 1 FROM dbo.DANH_MUC WITH (UPDLOCK, HOLDLOCK) WHERE Ma = m.Ma);

DECLARE @Goi table (
    MaDanhMuc varchar(40), Ma varchar(60) PRIMARY KEY, Ten nvarchar(120), TomTat nvarchar(240),
    MoTa nvarchar(1500), Gia decimal(18,0), SoSlot int, SoSlotDangDung int, NoiBat bit,
    MoTaAnh nvarchar(240), TepNguon varchar(150)
);
INSERT @Goi VALUES
    ('chan-dung', 'chan-dung-classic', N'Chân dung cổ điển', N'Khuôn mặt, biểu cảm và ánh sáng nhẹ.', N'Khung từ vai trở lên, tập trung vào biểu cảm và gương mặt. Phù hợp với avatar hoặc ảnh hồ sơ nhân vật.', 280000, 4, 1, 1,
        N'Chân dung nhân vật tóc đỏ, nền ấm', '2017-06-23_portrait-of-Pepper_by-David-Revoy'),
    ('chan-dung', 'chan-dung-sac-lua', N'Chân dung sắc lửa', N'Ánh sáng tương phản, sắc đỏ và vàng.', N'Tranh chân dung nhấn ánh sáng và chất liệu tóc, thêm các chi tiết phụ kiện quanh gương mặt.', 340000, 3, 1, 0,
        N'Nhân vật trong sắc đỏ và vàng của lửa', '2023-05-18_Queen-of-Fire_by-David-Revoy'),
    ('chan-dung', 'chan-dung-huyen-ao', N'Chân dung huyền ảo', N'Chân dung tông trầm với điểm sáng.', N'Phác họa gương mặt trong một bảng màu huyền ảo, với điểm sáng tập trung ở ánh mắt.', 360000, 2, 2, 0,
        N'Chân dung nhân vật với ánh sáng huyền ảo', '2020-04-19_mysterious_by-David-Revoy'),
    ('ban-than', 'ban-than-hoa-no', N'Bán thân hoa nở', N'Khung nửa người với chi tiết trang phục.', N'Thể hiện dáng và cử chỉ từ thắt lưng trở lên, kết hợp họa tiết hoa hoặc phông màu đơn giản.', 490000, 4, 1, 0,
        N'Nhân vật trong khung cảnh hoa nở', '2022-03-02_In-Bloom_by-David-Revoy'),
    ('ban-than', 'ban-than-anh-den', N'Bán thân ánh đèn', N'Nhân vật bán thân trong ánh sáng ấm.', N'Trọng tâm là nhân vật, biểu cảm và hướng sáng. Phông nền nhẹ hỗ trợ câu chuyện của tranh.', 560000, 3, 1, 1,
        N'Nhân vật bên nguồn sáng giữa bóng tối', '2024-11-11_Light-in-the-Darkness_by-David-Revoy'),
    ('toan-than', 'toan-than-lu-hanh', N'Toàn thân lữ hành', N'Dáng toàn thân và phụ kiện hành trình.', N'Vẽ nhân vật từ đầu đến chân, thể hiện dáng đứng, trang phục và những vật dụng nhân vật mang theo.', 730000, 3, 2, 0,
        N'Nhân vật chuẩn bị cho chuyến phiêu lưu', '2018-07-01_Adventure_by-David-Revoy'),
    ('toan-than', 'toan-than-steampunk', N'Toàn thân steampunk', N'Tạo hình và trang phục có nhiều lớp.', N'Tập trung vào tư thế, phom trang phục và phụ kiện đặc trưng với gam màu theo brief.', 850000, 2, 0, 0,
        N'Thiết kế trang phục steampunk của Saffron', '2020-05-09_Saffron-steampunk-clothes_by-David-Revoy'),
    ('chibi', 'chibi-meo-nho', N'Chibi mèo nhỏ', N'Tạo hình tròn, đường nét mềm.', N'Một nhân vật chibi với màu sắc nhẹ, biểu cảm rõ và nền đơn giản.', 220000, 5, 2, 0,
        N'Nhân vật đang ngủ trong minh họa tông dịu', '2022-06-30_Asleep_by-David-Revoy'),
    ('chibi', 'chibi-ban-dong-hanh', N'Chibi bạn đồng hành', N'Nhân vật nhỏ với điểm nhấn đáng yêu.', N'Tạo hình chibi cho nhân vật và một linh vật nhỏ dựa trên màu sắc, dáng và biểu cảm theo brief.', 310000, 4, 1, 1,
        N'Minh họa nhân vật nhỏ trong không gian ấm cúng', '2023-11-22_Cozy_by-David-Revoy'),
    ('chibi', 'chibi-rong-do', N'Chibi rồng đỏ', N'Tỷ lệ ngộ nghĩnh cho linh vật.', N'Tạo hình chibi cho sinh vật hoặc linh vật với dáng đơn giản, dễ nhận ra ở kích thước nhỏ.', 290000, 3, 0, 0,
        N'Nhân vật rồng đỏ với tạo hình ngộ nghĩnh', '2020-01-28_red-dragon-economist-from-komona_by-David-Revoy'),
    ('minh-hoa', 'minh-hoa-pho-mua', N'Minh họa phố mưa', N'Cảnh đô thị với ánh sáng và không khí.', N'Một khung cảnh có chiều sâu, nhiều lớp không gian và ánh sáng, phù hợp làm bìa hoặc minh họa truyện.', 1060000, 2, 1, 0,
        N'Minh họa thành phố dưới mưa', '2022-12-06_Rain-City_by-David-Revoy'),
    ('minh-hoa', 'minh-hoa-ho-mong', N'Minh họa hồ mộng', N'Cảnh kỳ ảo với bố cục kể chuyện.', N'Tranh minh họa toàn cảnh, phối màu theo chủ đề cùng một điểm nhấn nhân vật hoặc chi tiết câu chuyện.', 1240000, 2, 0, 0,
        N'Khung cảnh hồ nước trong tranh kỳ ảo', '2025-03-21_A-Dreamer-s-Lake_by-David-Revoy');

INSERT dbo.GOI_COMMISSION (DanhMucId, Ma, Ten, TomTat, MoTa, Gia, SoSlot, SoSlotDangDung, NoiBat)
SELECT d.Id, m.Ma, m.Ten, m.TomTat, m.MoTa, m.Gia, m.SoSlot, m.SoSlotDangDung, m.NoiBat
FROM @Goi AS m INNER JOIN dbo.DANH_MUC AS d ON d.Ma = m.MaDanhMuc
WHERE NOT EXISTS (SELECT 1 FROM dbo.GOI_COMMISSION WITH (UPDLOCK, HOLDLOCK) WHERE Ma = m.Ma);

INSERT dbo.TUY_CHON (GoiId, Ma, Ten, GiaThem, ThuTu)
SELECT g.Id, t.Ma, t.Ten, t.GiaThem, t.ThuTu
FROM @Goi AS m
INNER JOIN dbo.GOI_COMMISSION AS g ON g.Ma = m.Ma
CROSS APPLY (VALUES
    ('them-nhan-vat', N'Thêm một nhân vật', CEILING(m.Gia / 20000) * 10000, 1),
    ('them-chi-tiet', N'Thêm chi tiết trang phục hoặc đạo cụ', 80000, 2),
    ('giao-gap', N'Ưu tiên tiến độ', 120000, 3)
) AS t(Ma, Ten, GiaThem, ThuTu)
WHERE NOT EXISTS (SELECT 1 FROM dbo.TUY_CHON WITH (UPDLOCK, HOLDLOCK) WHERE GoiId = g.Id AND Ma = t.Ma);

INSERT dbo.ANH_PORTFOLIO (GoiId, TenTep, MoTaAnh, TacGia, NguonUrl, GiayPhepUrl, ThuTu)
SELECT g.Id, m.Ma + '.jpg', m.MoTaAnh, N'David Revoy',
    'https://www.peppercarrot.com/en/viewer/artworks__' + m.TepNguon + '.html',
    'https://creativecommons.org/licenses/by/4.0/', 1
FROM @Goi AS m INNER JOIN dbo.GOI_COMMISSION AS g ON g.Ma = m.Ma
WHERE NOT EXISTS (SELECT 1 FROM dbo.ANH_PORTFOLIO WITH (UPDLOCK, HOLDLOCK)
    WHERE GoiId = g.Id AND TenTep = m.Ma + '.jpg');

EXEC sys.sp_addextendedproperty @name = N'NaSmith.CatalogSeeded', @value = 1;
COMMIT TRANSACTION;
GO
