USE [CommissionNaSmith];
GO

SET NOCOUNT ON;
SET XACT_ABORT ON;
BEGIN TRANSACTION;

-- Dùng cùng hash BCrypt Enhanced cost 11 như bước demo đầu tiên.
DECLARE @Bam varchar(100) = '$2a$11$egvEOUbj/USvHOm9FP6.SeZl.lfcFlKlbqiTyfyjNSOPrwTc2LA9i';

INSERT dbo.TAI_KHOAN (HoTen, Email, DienThoai, VaiTro, HoatDong, MatKhauBam)
SELECT m.HoTen, m.Email, m.DienThoai, m.VaiTro, m.HoatDong, @Bam
FROM (VALUES
    (N'Nguyễn Minh Anh', N'minh-anh@nasmith.test', '0900000011', 'khach', 1),
    (N'Trần Gia Hân', N'gia-han@nasmith.test', '0900000012', 'khach', 1),
    (N'Lê Hoàng Nam', N'hoang-nam@nasmith.test', '0900000013', 'khach', 1),
    (N'Phạm Thảo Vy', N'thao-vy@nasmith.test', '0900000014', 'khach', 1),
    (N'Võ Nhật Linh', N'nhat-linh@nasmith.test', '0900000015', 'khach', 1),
    (N'Đặng Hải Yến', N'hai-yen@nasmith.test', '0900000016', 'khach', 1),
    (N'Bùi Khánh Duy', N'khanh-duy@nasmith.test', '0900000017', 'khach', 1),
    (N'Đỗ Thanh Trúc', N'thanh-truc@nasmith.test', '0900000018', 'khach', 0),
    (N'Ngô Mai Phương', N'mai-phuong@nasmith.test', '0900000019', 'staff', 1)
) AS m(HoTen, Email, DienThoai, VaiTro, HoatDong)
WHERE NOT EXISTS (SELECT 1 FROM dbo.TAI_KHOAN WITH (UPDLOCK, HOLDLOCK) WHERE Email = m.Email)
    AND NOT EXISTS (SELECT 1 FROM dbo.TAI_KHOAN WITH (UPDLOCK, HOLDLOCK) WHERE DienThoai = m.DienThoai);

COMMIT TRANSACTION;
GO
