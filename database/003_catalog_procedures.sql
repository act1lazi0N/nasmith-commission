USE [CommissionNaSmith];
GO

CREATE OR ALTER VIEW dbo.v_GoiCommissionCongKhai
AS
    SELECT g.Id, g.Ma, g.Ten, g.TomTat, g.MoTa, g.Gia, g.DanhMucId, d.Ten AS TenDanhMuc,
        g.SoSlot - g.SoSlotDangDung AS SlotCon, g.NoiBat, g.NgayTao, a.TenTep, a.MoTaAnh
    FROM dbo.GOI_COMMISSION AS g
    INNER JOIN dbo.DANH_MUC AS d ON d.Id = g.DanhMucId
    OUTER APPLY (
        SELECT TOP (1) a.TenTep, a.MoTaAnh
        FROM dbo.ANH_PORTFOLIO AS a
        WHERE a.GoiId = g.Id
        ORDER BY a.ThuTu, a.Id
    ) AS a
    WHERE g.HoatDong = 1 AND g.DaXoa = 0 AND d.HoatDong = 1 AND d.DaXoa = 0;
GO

CREATE OR ALTER PROCEDURE dbo.sp_DanhMuc_DanhSachCongKhai
AS
BEGIN
    SET NOCOUNT ON;

    SELECT d.Id, d.Ten, d.MoTa, COUNT(g.Id) AS SoGoi
    FROM dbo.DANH_MUC AS d
    LEFT JOIN dbo.GOI_COMMISSION AS g ON g.DanhMucId = d.Id AND g.HoatDong = 1 AND g.DaXoa = 0
    WHERE d.HoatDong = 1 AND d.DaXoa = 0
    GROUP BY d.Id, d.Ten, d.MoTa, d.ThuTu
    ORDER BY d.ThuTu, d.Id;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_GoiCommission_DanhSachCongKhai
    @TuKhoa nvarchar(100) = N'',
    @DanhMucId int = NULL,
    @GiaTu decimal(18,0) = NULL,
    @GiaDen decimal(18,0) = NULL,
    @SapXep varchar(12) = 'moi',
    @Trang int = 1
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Tim nvarchar(100) = REPLACE(REPLACE(@TuKhoa COLLATE Latin1_General_100_BIN2, N'đ', N'd'), N'Đ', N'D');
    SELECT Id, Ten, TomTat, Gia, TenDanhMuc, SlotCon, NgayTao, TenTep, MoTaAnh
    INTO #Goi
    FROM dbo.v_GoiCommissionCongKhai
    WHERE (@DanhMucId IS NULL OR DanhMucId = @DanhMucId)
        AND (@GiaTu IS NULL OR Gia >= @GiaTu) AND (@GiaDen IS NULL OR Gia <= @GiaDen)
        AND (@Tim = N'' OR CHARINDEX(@Tim COLLATE Latin1_General_100_CI_AI,
            REPLACE(REPLACE(CONCAT(Ten, N' ', TenDanhMuc, N' ', TomTat) COLLATE Latin1_General_100_BIN2,
                N'đ', N'd'), N'Đ', N'D') COLLATE Latin1_General_100_CI_AI) > 0);

    DECLARE @KichThuocTrang int = 6;
    DECLARE @Tong int = (SELECT COUNT(*) FROM #Goi);
    DECLARE @SoTrang int = CASE WHEN @Tong = 0 THEN 1 ELSE (@Tong - 1) / @KichThuocTrang + 1 END;
    SET @Trang = CASE WHEN @Trang < 1 OR @Trang IS NULL THEN 1 WHEN @Trang > @SoTrang THEN @SoTrang ELSE @Trang END;

    SELECT @Tong AS Tong, @Trang AS Trang, @SoTrang AS SoTrang;
    SELECT Id, Ten, TomTat, Gia, TenDanhMuc, SlotCon, TenTep, MoTaAnh
    FROM #Goi
    ORDER BY CASE WHEN @SapXep = 'gia_tang' THEN Gia END,
        CASE WHEN @SapXep = 'gia_giam' THEN Gia END DESC,
        NgayTao DESC, Id DESC
    OFFSET (@Trang - 1) * @KichThuocTrang ROWS FETCH NEXT @KichThuocTrang ROWS ONLY;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_GoiCommission_ChiTietCongKhai @Id int
AS
BEGIN
    SET NOCOUNT ON;

    SELECT Id, Ten, TenDanhMuc, DanhMucId, TomTat, MoTa, Gia, SlotCon
    FROM dbo.v_GoiCommissionCongKhai WHERE Id = @Id;

    SELECT a.TenTep, a.MoTaAnh, a.TacGia, a.NguonUrl, a.GiayPhepUrl
    FROM dbo.ANH_PORTFOLIO AS a
    INNER JOIN dbo.v_GoiCommissionCongKhai AS g ON a.GoiId = g.Id
    WHERE a.GoiId = @Id
    ORDER BY a.ThuTu, a.Id;

    SELECT t.Ten, t.GiaThem
    FROM dbo.TUY_CHON AS t
    INNER JOIN dbo.v_GoiCommissionCongKhai AS g ON t.GoiId = g.Id
    WHERE t.GoiId = @Id AND t.HoatDong = 1 AND t.DaXoa = 0
    ORDER BY t.ThuTu, t.Id;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_Catalog_TrangChu
AS
BEGIN
    SET NOCOUNT ON;

    SELECT CAST(CASE WHEN COUNT(CASE WHEN SlotCon > 0 THEN 1 END) > 0 THEN 1 ELSE 0 END AS bit) AS ConSlot,
        COUNT(CASE WHEN SlotCon > 0 THEN 1 END) AS SoGoi,
        (SELECT COUNT(*) FROM dbo.DANH_MUC WHERE HoatDong = 1 AND DaXoa = 0) AS SoDanhMuc,
        COALESCE(SUM(CAST(SlotCon AS bigint)), 0) AS TongSlotCon,
        MIN(Gia) AS GiaTu
    FROM dbo.v_GoiCommissionCongKhai;

    SELECT d.Id, d.Ten, d.MoTa, dem.SoGoi, anh.GoiId, anh.TenTep, anh.MoTaAnh,
        anh.TacGia, anh.NguonUrl, anh.GiayPhepUrl
    FROM dbo.DANH_MUC AS d
    CROSS APPLY (
        SELECT COUNT(*) AS SoGoi, MIN(g.Id) AS GoiId
        FROM dbo.v_GoiCommissionCongKhai AS g
        WHERE g.DanhMucId = d.Id
    ) AS dem
    OUTER APPLY (
        SELECT TOP (1) a.GoiId, a.TenTep, a.MoTaAnh, a.TacGia, a.NguonUrl, a.GiayPhepUrl
        FROM dbo.ANH_PORTFOLIO AS a
        WHERE a.GoiId = dem.GoiId
        ORDER BY a.ThuTu, a.Id
    ) AS anh
    WHERE d.HoatDong = 1 AND d.DaXoa = 0
    ORDER BY d.ThuTu, d.Id;

    SELECT TOP (3) g.Id, g.Ten, g.TomTat, g.Gia, g.TenDanhMuc, g.SlotCon,
        anh.TenTep, anh.MoTaAnh, anh.TacGia, anh.NguonUrl, anh.GiayPhepUrl
    FROM dbo.v_GoiCommissionCongKhai AS g
    OUTER APPLY (
        SELECT TOP (1) a.TenTep, a.MoTaAnh, a.TacGia, a.NguonUrl, a.GiayPhepUrl
        FROM dbo.ANH_PORTFOLIO AS a
        WHERE a.GoiId = g.Id
        ORDER BY a.ThuTu, a.Id
    ) AS anh
    WHERE g.NoiBat = 1
    ORDER BY g.Id;

    SELECT TOP (6) g.Id, a.TenTep, a.MoTaAnh, a.TacGia, a.NguonUrl, a.GiayPhepUrl
    FROM dbo.ANH_PORTFOLIO AS a
    INNER JOIN dbo.v_GoiCommissionCongKhai AS g ON a.GoiId = g.Id
    ORDER BY a.Id DESC;

    SELECT TOP (1) g.Id, g.Ten, g.TenDanhMuc, g.Gia, a.TenTep, a.MoTaAnh,
        a.TacGia, a.NguonUrl, a.GiayPhepUrl
    FROM dbo.v_GoiCommissionCongKhai AS g
    INNER JOIN dbo.ANH_PORTFOLIO AS a ON a.GoiId = g.Id
    WHERE g.NoiBat = 1
    ORDER BY g.Id, a.ThuTu, a.Id;
END;
GO
