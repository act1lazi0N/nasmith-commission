USE [CommissionNaSmith];
GO

SET XACT_ABORT ON;
BEGIN TRANSACTION;

IF OBJECT_ID(N'dbo.DANH_GIA', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.DANH_GIA (
        Id int IDENTITY(1,1) NOT NULL CONSTRAINT PK_DANH_GIA PRIMARY KEY,
        GoiId int NOT NULL CONSTRAINT FK_DANH_GIA_GOI REFERENCES dbo.GOI_COMMISSION(Id),
        DonId int NULL CONSTRAINT FK_DANH_GIA_DON REFERENCES dbo.DON_COMMISSION(Id),
        NguoiTaoId int NULL CONSTRAINT FK_DANH_GIA_NGUOI_TAO REFERENCES dbo.TAI_KHOAN(Id),
        NguoiSuaId int NULL CONSTRAINT FK_DANH_GIA_NGUOI_SUA REFERENCES dbo.TAI_KHOAN(Id),
        TenHienThi nvarchar(80) NOT NULL,
        SoSao tinyint NOT NULL CONSTRAINT CK_DANH_GIA_SoSao CHECK (SoSao BETWEEN 1 AND 5),
        NoiDung nvarchar(1000) NOT NULL,
        Nguon varchar(5) NOT NULL,
        TrangThai varchar(10) NOT NULL CONSTRAINT DF_DANH_GIA_TrangThai DEFAULT ('cho_duyet'),
        DaXoa bit NOT NULL CONSTRAINT DF_DANH_GIA_DaXoa DEFAULT (0),
        PhienBan int NOT NULL CONSTRAINT DF_DANH_GIA_PhienBan DEFAULT (1),
        NgayTao datetime2(7) NOT NULL CONSTRAINT DF_DANH_GIA_NgayTao DEFAULT (SYSUTCDATETIME()),
        NgayCapNhat datetime2(7) NOT NULL CONSTRAINT DF_DANH_GIA_NgayCapNhat DEFAULT (SYSUTCDATETIME()),
        DuyetLuc datetime2(7) NULL,
        CONSTRAINT CK_DANH_GIA_TrangThai CHECK (TrangThai IN ('cho_duyet', 'da_duyet', 'da_an')),
        CONSTRAINT CK_DANH_GIA_PhienBan CHECK (PhienBan >= 1),
        CONSTRAINT CK_DANH_GIA_Nguon CHECK (
            (Nguon = 'khach' AND DonId IS NOT NULL AND NguoiTaoId IS NOT NULL)
            OR (Nguon = 'admin' AND DonId IS NULL AND NguoiTaoId IS NOT NULL)
            OR (Nguon = 'mau' AND DonId IS NULL))
    );
    CREATE UNIQUE INDEX UX_DANH_GIA_Don_Goi ON dbo.DANH_GIA (DonId, GoiId) WHERE DonId IS NOT NULL;
    CREATE UNIQUE INDEX UX_DANH_GIA_Mau ON dbo.DANH_GIA (GoiId) WHERE Nguon = 'mau';
    CREATE INDEX IX_DANH_GIA_CongKhai ON dbo.DANH_GIA (GoiId, DuyetLuc DESC, Id DESC)
        WHERE TrangThai = 'da_duyet' AND DaXoa = 0;
END;

COMMIT TRANSACTION;
GO
