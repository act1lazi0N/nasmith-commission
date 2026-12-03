USE [CommissionNaSmith];
GO

SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @Demo table (
    Email nvarchar(254) COLLATE Latin1_General_100_BIN2 PRIMARY KEY,
    VaiTro varchar(10) COLLATE Latin1_General_100_BIN2 NOT NULL
);
INSERT @Demo VALUES
    (N'demo-khach@nasmith.test', 'khach'),
    (N'demo-staff@nasmith.test', 'staff'),
    (N'demo-admin@nasmith.test', 'admin');

BEGIN TRANSACTION;

IF EXISTS (
    SELECT 1
    FROM @Demo AS m
    LEFT JOIN dbo.TAI_KHOAN AS t WITH (UPDLOCK, HOLDLOCK)
        ON t.Email = m.Email AND t.HoatDong = 1 AND t.DaXoa = 0
    WHERE t.Id IS NULL
)
    THROW 51001, N'Hãy đăng ký và kích hoạt ba tài khoản demo-khach, demo-staff, demo-admin với đuôi @nasmith.test trước.', 1;

UPDATE t
SET VaiTro = m.VaiTro, PhienBanXacThuc = t.PhienBanXacThuc + 1
FROM dbo.TAI_KHOAN AS t
INNER JOIN @Demo AS m ON m.Email = t.Email
WHERE t.HoatDong = 1 AND t.DaXoa = 0 AND t.VaiTro <> m.VaiTro;

SELECT t.Email, t.VaiTro FROM dbo.TAI_KHOAN AS t
INNER JOIN @Demo AS m ON m.Email = t.Email
ORDER BY t.Email;

COMMIT TRANSACTION;
GO
