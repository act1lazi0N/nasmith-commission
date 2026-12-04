USE [CommissionNaSmith];
GO

SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @Demo table (
    Email nvarchar(254) COLLATE Latin1_General_100_BIN2 PRIMARY KEY,
    DienThoai varchar(10) COLLATE Latin1_General_100_BIN2 NOT NULL,
    HoTen nvarchar(100) NOT NULL,
    VaiTro varchar(10) COLLATE Latin1_General_100_BIN2 NOT NULL
);
INSERT @Demo VALUES
    (N'demo-khach@nasmith.test', '0900000001', N'Khách demo', 'khach'),
    (N'demo-staff@nasmith.test', '0900000002', N'Nhân viên demo', 'staff'),
    (N'demo-admin@nasmith.test', '0900000003', N'Quản trị viên demo', 'admin');

-- BCrypt.Net.BCrypt.EnhancedHashPassword("nasmith-demo", 11).
DECLARE @Bam varchar(100) = '$2a$11$egvEOUbj/USvHOm9FP6.SeZl.lfcFlKlbqiTyfyjNSOPrwTc2LA9i';

BEGIN TRANSACTION;

IF EXISTS (
    SELECT 1
    FROM @Demo AS m
    INNER JOIN dbo.TAI_KHOAN AS t WITH (UPDLOCK, HOLDLOCK) ON t.DienThoai = m.DienThoai
    WHERE t.Email <> m.Email
)
    THROW 51001, N'Một số điện thoại demo (0900000001, 0900000002, 0900000003) đang thuộc tài khoản khác.', 1;

INSERT dbo.TAI_KHOAN (Email, DienThoai, HoTen, VaiTro, MatKhauBam)
SELECT m.Email, m.DienThoai, m.HoTen, m.VaiTro, @Bam
FROM @Demo AS m
WHERE NOT EXISTS (SELECT 1 FROM dbo.TAI_KHOAN WITH (UPDLOCK, HOLDLOCK) WHERE Email = m.Email);

UPDATE t
SET VaiTro = m.VaiTro, MatKhauBam = @Bam, DienThoai = m.DienThoai,
    PhienBanXacThuc = t.PhienBanXacThuc + thayDoi.XacThuc
FROM dbo.TAI_KHOAN AS t
INNER JOIN @Demo AS m ON m.Email = t.Email
CROSS APPLY (VALUES (CASE WHEN CONVERT(varbinary(10), t.VaiTro) <> CONVERT(varbinary(10), m.VaiTro)
    OR CONVERT(varbinary(100), t.MatKhauBam) <> CONVERT(varbinary(100), @Bam)
    THEN 1 ELSE 0 END)) AS thayDoi(XacThuc)
WHERE thayDoi.XacThuc = 1 OR t.DienThoai <> m.DienThoai;

SELECT t.Email, t.VaiTro FROM dbo.TAI_KHOAN AS t
INNER JOIN @Demo AS m ON m.Email = t.Email
ORDER BY t.Email;

COMMIT TRANSACTION;
GO
