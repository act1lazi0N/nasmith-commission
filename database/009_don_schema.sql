USE [CommissionNaSmith];
GO

SET XACT_ABORT ON;
BEGIN TRANSACTION;

IF OBJECT_ID(N'dbo.DIEU_KHOAN', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.DIEU_KHOAN (
        Id int IDENTITY(1,1) NOT NULL CONSTRAINT PK_DIEU_KHOAN PRIMARY KEY,
        PhienBan nvarchar(20) NOT NULL CONSTRAINT UQ_DIEU_KHOAN_PhienBan UNIQUE,
        TieuDe nvarchar(120) NOT NULL,
        NgayHieuLuc date NOT NULL,
        TrangThai varchar(10) NOT NULL,
        NgayTao datetime2(7) NOT NULL CONSTRAINT DF_DIEU_KHOAN_NgayTao DEFAULT (SYSUTCDATETIME()),
        CONSTRAINT CK_DIEU_KHOAN_TrangThai CHECK (TrangThai IN ('nhap', 'ap_dung', 'luu_tru'))
    );
    CREATE UNIQUE INDEX UX_DIEU_KHOAN_ApDung ON dbo.DIEU_KHOAN (TrangThai) WHERE TrangThai = 'ap_dung';
END;

IF OBJECT_ID(N'dbo.DIEU_KHOAN_MUC', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.DIEU_KHOAN_MUC (
        DieuKhoanId int NOT NULL CONSTRAINT FK_DIEU_KHOAN_MUC_DIEU_KHOAN REFERENCES dbo.DIEU_KHOAN(Id),
        ThuTu int NOT NULL CONSTRAINT CK_DIEU_KHOAN_MUC_ThuTu CHECK (ThuTu > 0),
        TieuDe nvarchar(120) NOT NULL,
        NoiDung nvarchar(max) NOT NULL,
        CONSTRAINT PK_DIEU_KHOAN_MUC PRIMARY KEY (DieuKhoanId, ThuTu)
    );
END;

IF OBJECT_ID(N'dbo.DON_COMMISSION', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.DON_COMMISSION (
        Id int IDENTITY(1,1) NOT NULL CONSTRAINT PK_DON_COMMISSION PRIMARY KEY,
        Ma AS CONVERT(varchar(8), 'NS' + RIGHT('000000' + CONVERT(varchar(10), Id), 6)) PERSISTED,
        TaiKhoanId int NOT NULL CONSTRAINT FK_DON_COMMISSION_TAI_KHOAN REFERENCES dbo.TAI_KHOAN(Id),
        MaYeuCau uniqueidentifier NOT NULL,
        TrangThai varchar(24) NOT NULL CONSTRAINT DF_DON_COMMISSION_TrangThai DEFAULT ('cho_xac_nhan'),
        TieuDe nvarchar(120) NOT NULL,
        Brief nvarchar(4000) NOT NULL,
        LienHeThem nvarchar(200) NULL,
        HanMongMuon date NULL,
        TongTien decimal(18,0) NOT NULL,
        TienCoc decimal(18,0) NOT NULL,
        SoLuotSuaCon int NOT NULL CONSTRAINT DF_DON_COMMISSION_SoLuotSuaCon DEFAULT (2),
        DieuKhoanId int NOT NULL CONSTRAINT FK_DON_COMMISSION_DIEU_KHOAN REFERENCES dbo.DIEU_KHOAN(Id),
        NgayDongY datetime2(7) NOT NULL,
        NgayTao datetime2(7) NOT NULL CONSTRAINT DF_DON_COMMISSION_NgayTao DEFAULT (SYSUTCDATETIME()),
        NgayCapNhat datetime2(7) NOT NULL CONSTRAINT DF_DON_COMMISSION_NgayCapNhat DEFAULT (SYSUTCDATETIME()),
        KhachXemLuc datetime2(7) NULL,
        PhienBan int NOT NULL CONSTRAINT DF_DON_COMMISSION_PhienBan DEFAULT (1),
        LuuTru bit NOT NULL CONSTRAINT DF_DON_COMMISSION_LuuTru DEFAULT (0),
        CONSTRAINT UQ_DON_COMMISSION_Ma UNIQUE (Ma),
        CONSTRAINT UQ_DON_COMMISSION_TaiKhoan_MaYeuCau UNIQUE (TaiKhoanId, MaYeuCau),
        CONSTRAINT CK_DON_COMMISSION_Id CHECK (Id BETWEEN 1 AND 999999),
        CONSTRAINT CK_DON_COMMISSION_TrangThai CHECK (TrangThai IN (
            'cho_xac_nhan', 'cho_dat_coc', 'dang_phac_thao', 'cho_duyet_phac_thao',
            'dang_hoan_thien', 'cho_thanh_toan', 'da_giao', 'tu_choi', 'da_huy')),
        CONSTRAINT CK_DON_COMMISSION_Tien CHECK (TongTien >= 0 AND TienCoc BETWEEN 0 AND TongTien),
        CONSTRAINT CK_DON_COMMISSION_SoLuotSuaCon CHECK (SoLuotSuaCon >= 0),
        CONSTRAINT CK_DON_COMMISSION_PhienBan CHECK (PhienBan >= 1)
    );
    CREATE INDEX IX_DON_COMMISSION_TaiKhoan_NgayTao ON dbo.DON_COMMISSION (TaiKhoanId, NgayTao DESC, Id DESC);
END;

IF OBJECT_ID(N'dbo.CHI_TIET_DON', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.CHI_TIET_DON (
        Id int IDENTITY(1,1) NOT NULL CONSTRAINT PK_CHI_TIET_DON PRIMARY KEY,
        DonId int NOT NULL CONSTRAINT FK_CHI_TIET_DON_DON_COMMISSION REFERENCES dbo.DON_COMMISSION(Id),
        STT int NOT NULL CONSTRAINT CK_CHI_TIET_DON_STT CHECK (STT BETWEEN 1 AND 6),
        GoiId int NOT NULL CONSTRAINT FK_CHI_TIET_DON_GOI_COMMISSION REFERENCES dbo.GOI_COMMISSION(Id),
        TenGoi nvarchar(120) NOT NULL,
        TenDanhMuc nvarchar(100) NOT NULL,
        GiaGoi decimal(18,0) NOT NULL,
        ThanhTien decimal(18,0) NOT NULL,
        CONSTRAINT UQ_CHI_TIET_DON_Don_STT UNIQUE (DonId, STT),
        CONSTRAINT CK_CHI_TIET_DON_Tien CHECK (GiaGoi >= 0 AND ThanhTien >= GiaGoi)
    );
END;

IF OBJECT_ID(N'dbo.CHI_TIET_TUY_CHON', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.CHI_TIET_TUY_CHON (
        ChiTietId int NOT NULL CONSTRAINT FK_CHI_TIET_TUY_CHON_CHI_TIET_DON REFERENCES dbo.CHI_TIET_DON(Id),
        TuyChonId int NOT NULL CONSTRAINT FK_CHI_TIET_TUY_CHON_TUY_CHON REFERENCES dbo.TUY_CHON(Id),
        TenTuyChon nvarchar(120) NOT NULL,
        GiaThem decimal(18,0) NOT NULL CONSTRAINT CK_CHI_TIET_TUY_CHON_Gia CHECK (GiaThem >= 0),
        SoLuong int NOT NULL CONSTRAINT CK_CHI_TIET_TUY_CHON_SoLuong CHECK (SoLuong BETWEEN 1 AND 5),
        CONSTRAINT PK_CHI_TIET_TUY_CHON PRIMARY KEY (ChiTietId, TuyChonId)
    );
END;

IF OBJECT_ID(N'dbo.ANH_THAM_CHIEU', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.ANH_THAM_CHIEU (
        Id int IDENTITY(1,1) NOT NULL CONSTRAINT PK_ANH_THAM_CHIEU PRIMARY KEY,
        DonId int NOT NULL CONSTRAINT FK_ANH_THAM_CHIEU_DON_COMMISSION REFERENCES dbo.DON_COMMISSION(Id),
        TenTep uniqueidentifier NOT NULL CONSTRAINT UQ_ANH_THAM_CHIEU_TenTep UNIQUE,
        TenGoc nvarchar(255) NOT NULL,
        LoaiNoiDung varchar(10) NOT NULL CONSTRAINT CK_ANH_THAM_CHIEU_Loai CHECK (LoaiNoiDung IN ('image/jpeg', 'image/png')),
        KichThuoc int NOT NULL CONSTRAINT CK_ANH_THAM_CHIEU_KichThuoc CHECK (KichThuoc BETWEEN 1 AND 5242880),
        ThuTu int NOT NULL CONSTRAINT CK_ANH_THAM_CHIEU_ThuTu CHECK (ThuTu BETWEEN 1 AND 5),
        CONSTRAINT UQ_ANH_THAM_CHIEU_Don_ThuTu UNIQUE (DonId, ThuTu)
    );
END;

IF OBJECT_ID(N'dbo.LICH_SU_TRANG_THAI', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.LICH_SU_TRANG_THAI (
        Id int IDENTITY(1,1) NOT NULL CONSTRAINT PK_LICH_SU_TRANG_THAI PRIMARY KEY,
        DonId int NOT NULL CONSTRAINT FK_LICH_SU_TRANG_THAI_DON_COMMISSION REFERENCES dbo.DON_COMMISSION(Id),
        TrangThaiCu varchar(24) NULL,
        TrangThaiMoi varchar(24) NOT NULL,
        NguoiDoiId int NULL CONSTRAINT FK_LICH_SU_TRANG_THAI_TAI_KHOAN REFERENCES dbo.TAI_KHOAN(Id),
        GhiChu nvarchar(500) NULL,
        ThoiDiem datetime2(7) NOT NULL CONSTRAINT DF_LICH_SU_TRANG_THAI_ThoiDiem DEFAULT (SYSUTCDATETIME()),
        CONSTRAINT CK_LICH_SU_TRANG_THAI_Cu CHECK (TrangThaiCu IN (
            'cho_xac_nhan', 'cho_dat_coc', 'dang_phac_thao', 'cho_duyet_phac_thao',
            'dang_hoan_thien', 'cho_thanh_toan', 'da_giao', 'tu_choi', 'da_huy')),
        CONSTRAINT CK_LICH_SU_TRANG_THAI_Moi CHECK (TrangThaiMoi IN (
            'cho_xac_nhan', 'cho_dat_coc', 'dang_phac_thao', 'cho_duyet_phac_thao',
            'dang_hoan_thien', 'cho_thanh_toan', 'da_giao', 'tu_choi', 'da_huy'))
    );
    CREATE INDEX IX_LICH_SU_TRANG_THAI_Don_ThoiDiem ON dbo.LICH_SU_TRANG_THAI (DonId, ThoiDiem, Id);
END;

IF OBJECT_ID(N'dbo.TIEN_DO', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.TIEN_DO (
        Id int IDENTITY(1,1) NOT NULL CONSTRAINT PK_TIEN_DO PRIMARY KEY,
        DonId int NOT NULL CONSTRAINT FK_TIEN_DO_DON_COMMISSION REFERENCES dbo.DON_COMMISSION(Id),
        TieuDe nvarchar(120) NOT NULL,
        GhiChu nvarchar(2000) NOT NULL,
        TenTepAnh varchar(40) NULL,
        NguoiDangId int NOT NULL CONSTRAINT FK_TIEN_DO_TAI_KHOAN REFERENCES dbo.TAI_KHOAN(Id),
        ThoiDiem datetime2(7) NOT NULL CONSTRAINT DF_TIEN_DO_ThoiDiem DEFAULT (SYSUTCDATETIME()),
        HienThi bit NOT NULL CONSTRAINT DF_TIEN_DO_HienThi DEFAULT (1),
        NgaySua datetime2(7) NULL
    );
    CREATE INDEX IX_TIEN_DO_Don_HienThi_ThoiDiem ON dbo.TIEN_DO (DonId, HienThi, ThoiDiem DESC, Id DESC);
END;

IF OBJECT_ID(N'dbo.THANH_TOAN', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.THANH_TOAN (
        Id int IDENTITY(1,1) NOT NULL CONSTRAINT PK_THANH_TOAN PRIMARY KEY,
        DonId int NOT NULL CONSTRAINT FK_THANH_TOAN_DON_COMMISSION REFERENCES dbo.DON_COMMISSION(Id),
        Loai varchar(10) NOT NULL CONSTRAINT CK_THANH_TOAN_Loai CHECK (Loai IN ('coc', 'con_lai')),
        SoTien decimal(18,0) NOT NULL CONSTRAINT CK_THANH_TOAN_SoTien CHECK (SoTien >= 0),
        MaChuyenKhoan nvarchar(100) NOT NULL,
        NguoiXacNhanId int NOT NULL CONSTRAINT FK_THANH_TOAN_TAI_KHOAN REFERENCES dbo.TAI_KHOAN(Id),
        ThoiDiem datetime2(7) NOT NULL CONSTRAINT DF_THANH_TOAN_ThoiDiem DEFAULT (SYSUTCDATETIME())
    );
    CREATE INDEX IX_THANH_TOAN_Don ON dbo.THANH_TOAN (DonId);
END;

IF TYPE_ID(N'dbo.DongDatDon') IS NULL
    CREATE TYPE dbo.DongDatDon AS TABLE (STT int PRIMARY KEY, GoiId int NOT NULL);

IF TYPE_ID(N'dbo.TuyChonDatDon') IS NULL
    CREATE TYPE dbo.TuyChonDatDon AS TABLE (
        STT int NOT NULL, TuyChonId int NOT NULL, SoLuong int NOT NULL, PRIMARY KEY (STT, TuyChonId));

IF TYPE_ID(N'dbo.AnhDatDon') IS NULL
    CREATE TYPE dbo.AnhDatDon AS TABLE (
        ThuTu int PRIMARY KEY, TenTep uniqueidentifier NOT NULL UNIQUE, TenGoc nvarchar(255) NOT NULL,
        LoaiNoiDung varchar(10) NOT NULL, KichThuoc int NOT NULL);

COMMIT TRANSACTION;
GO
