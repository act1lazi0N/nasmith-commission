USE [CommissionNaSmith];
GO

CREATE OR ALTER PROCEDURE dbo.sp_QT_KiemTraQuyen
    @NguoiThucHienId int, @ChiAdmin bit = 0, @VaiTro varchar(10) = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @VaiTro = NULL;
    SELECT @VaiTro = VaiTro FROM dbo.TAI_KHOAN WITH (HOLDLOCK)
    WHERE Id = @NguoiThucHienId AND HoatDong = 1 AND DaXoa = 0;

    IF @VaiTro IS NULL OR @VaiTro NOT IN ('admin', 'staff') OR (@ChiAdmin = 1 AND @VaiTro <> 'admin')
        THROW 53001, N'Bạn không có quyền thực hiện thao tác này.', 1;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_QT_DanhMuc_DanhSach
    @NguoiThucHienId int, @TuKhoa nvarchar(100) = N'', @HoatDong bit = NULL
AS
BEGIN
    SET NOCOUNT ON;
    EXEC dbo.sp_QT_KiemTraQuyen @NguoiThucHienId;

    SELECT d.Id, d.Ma, d.Ten, d.MoTa, d.ThuTu, d.HoatDong, d.PhienBan,
        (SELECT COUNT(*) FROM dbo.GOI_COMMISSION AS g WHERE g.DanhMucId = d.Id AND g.DaXoa = 0) AS SoGoi
    FROM dbo.DANH_MUC AS d
    WHERE d.DaXoa = 0 AND (@HoatDong IS NULL OR d.HoatDong = @HoatDong)
        AND (COALESCE(@TuKhoa, N'') = N'' OR CHARINDEX(@TuKhoa, d.Ten) > 0)
    ORDER BY d.ThuTu, d.Id;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_QT_DanhMuc_Lay
    @NguoiThucHienId int, @Id int
AS
BEGIN
    SET NOCOUNT ON;
    EXEC dbo.sp_QT_KiemTraQuyen @NguoiThucHienId;

    SELECT d.Id, d.Ma, d.Ten, d.MoTa, d.ThuTu, d.HoatDong, d.PhienBan,
        (SELECT COUNT(*) FROM dbo.GOI_COMMISSION AS g WHERE g.DanhMucId = d.Id AND g.DaXoa = 0) AS SoGoi
    FROM dbo.DANH_MUC AS d WHERE d.Id = @Id AND d.DaXoa = 0;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_QT_DanhMuc_Luu
    @NguoiThucHienId int, @Id int = NULL, @PhienBan int = NULL,
    @Ma varchar(40), @Ten nvarchar(100), @MoTa nvarchar(300), @ThuTu int, @HoatDong bit
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRANSACTION;
    EXEC dbo.sp_QT_KiemTraQuyen @NguoiThucHienId;

    IF LEN(@Ma) = 0 OR @Ma COLLATE Latin1_General_100_BIN2 LIKE '%[^a-z0-9-]%'
        OR LEN(LTRIM(@Ten)) = 0 OR @Ma IS NULL OR @Ten IS NULL OR @MoTa IS NULL
        OR @ThuTu IS NULL OR @HoatDong IS NULL
        THROW 53008, N'Thông tin danh mục, gói hoặc tùy chọn không hợp lệ.', 1;

    IF @Id IS NOT NULL
    BEGIN
        DECLARE @HienTai int;
        SELECT @HienTai = PhienBan FROM dbo.DANH_MUC WITH (UPDLOCK, HOLDLOCK)
        WHERE Id = @Id AND DaXoa = 0;
        IF @HienTai IS NULL THROW 53002, N'Không tìm thấy bản ghi.', 1;
        IF @PhienBan IS NULL OR @HienTai <> @PhienBan
            THROW 53004, N'Dữ liệu vừa được người khác cập nhật, hãy tải lại.', 1;
    END;

    IF EXISTS (SELECT 1 FROM dbo.DANH_MUC WITH (UPDLOCK, HOLDLOCK)
        WHERE Ma = @Ma AND (@Id IS NULL OR Id <> @Id))
        THROW 53003, N'Mã đã được sử dụng.', 1;

    IF @Id IS NULL
    BEGIN
        INSERT dbo.DANH_MUC (Ma, Ten, MoTa, ThuTu, HoatDong)
        VALUES (@Ma, @Ten, @MoTa, @ThuTu, @HoatDong);
        SET @Id = CONVERT(int, SCOPE_IDENTITY());
    END
    ELSE
        UPDATE dbo.DANH_MUC SET Ma = @Ma, Ten = @Ten, MoTa = @MoTa, ThuTu = @ThuTu,
            HoatDong = @HoatDong, NgayCapNhat = SYSUTCDATETIME(), PhienBan = PhienBan + 1
        WHERE Id = @Id;

    COMMIT TRANSACTION;
    SELECT @Id AS Id;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_QT_DanhMuc_Xoa
    @NguoiThucHienId int, @Id int, @PhienBan int
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRANSACTION;
    EXEC dbo.sp_QT_KiemTraQuyen @NguoiThucHienId;

    DECLARE @HienTai int;
    SELECT @HienTai = PhienBan FROM dbo.DANH_MUC WITH (UPDLOCK, HOLDLOCK) WHERE Id = @Id AND DaXoa = 0;
    IF @HienTai IS NULL THROW 53002, N'Không tìm thấy bản ghi.', 1;
    IF @PhienBan IS NULL OR @HienTai <> @PhienBan
        THROW 53004, N'Dữ liệu vừa được người khác cập nhật, hãy tải lại.', 1;

    DECLARE @SoGoi int = (SELECT COUNT(*) FROM dbo.GOI_COMMISSION WHERE DanhMucId = @Id AND DaXoa = 0);
    IF @SoGoi > 0
    BEGIN
        -- Trả số gói tại thời điểm kiểm tra, cùng mã lỗi để trang hiển thị.
        COMMIT TRANSACTION;
        SELECT 53005 AS MaLoi, @SoGoi AS SoGoi;
        RETURN;
    END;

    UPDATE dbo.DANH_MUC SET DaXoa = 1, HoatDong = 0, PhienBan = PhienBan + 1, NgayCapNhat = SYSUTCDATETIME()
    WHERE Id = @Id;
    COMMIT TRANSACTION;
    SELECT 0 AS MaLoi, 0 AS SoGoi;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_QT_Goi_DanhSach
    @NguoiThucHienId int, @TuKhoa nvarchar(120) = N'', @DanhMucId int = NULL,
    @TrangThai varchar(12) = '', @SapXep varchar(12) = 'moi', @Trang int = 1
AS
BEGIN
    SET NOCOUNT ON;
    EXEC dbo.sp_QT_KiemTraQuyen @NguoiThucHienId;

    SELECT g.Id, g.Ma, g.Ten, d.Ten AS TenDanhMuc, g.Gia, g.SoSlot, g.SoSlotDangDung, g.NoiBat, g.PhienBan,
        g.NgayTao, g.SoSlot - g.SoSlotDangDung AS SlotCon, tt.TrangThai, a.TenTep, a.MoTaAnh
    INTO #Goi
    FROM dbo.GOI_COMMISSION AS g
    INNER JOIN dbo.DANH_MUC AS d ON d.Id = g.DanhMucId
    CROSS APPLY (VALUES (CASE WHEN g.HoatDong = 0 OR d.HoatDong = 0 OR d.DaXoa = 1 THEN 'an'
        WHEN g.SoSlot = g.SoSlotDangDung THEN 'het_slot' ELSE 'hien_thi' END)) AS tt(TrangThai)
    OUTER APPLY (SELECT TOP (1) TenTep, MoTaAnh FROM dbo.ANH_PORTFOLIO WHERE GoiId = g.Id ORDER BY ThuTu, Id) AS a
    WHERE g.DaXoa = 0 AND (@DanhMucId IS NULL OR g.DanhMucId = @DanhMucId)
        AND (COALESCE(@TrangThai, '') = '' OR tt.TrangThai = @TrangThai)
        AND (COALESCE(@TuKhoa, N'') = N'' OR CHARINDEX(@TuKhoa, g.Ten) > 0 OR CHARINDEX(@TuKhoa, g.Ma) > 0);

    DECLARE @Tong int = (SELECT COUNT(*) FROM #Goi);
    DECLARE @SoTrang int = CASE WHEN @Tong = 0 THEN 1 ELSE (@Tong - 1) / 10 + 1 END;
    SET @Trang = CASE WHEN @Trang > @SoTrang THEN @SoTrang WHEN COALESCE(@Trang, 0) < 1 THEN 1 ELSE @Trang END;

    SELECT g.*, (SELECT COUNT(DISTINCT c.DonId) FROM dbo.CHI_TIET_DON AS c
        INNER JOIN dbo.DON_COMMISSION AS don ON don.Id = c.DonId
        WHERE c.GoiId = g.Id AND don.TrangThai NOT IN ('da_giao', 'tu_choi', 'da_huy')) AS SoDonMo
    FROM #Goi AS g
    ORDER BY CASE WHEN @SapXep = 'ten' THEN g.Ten END,
        CASE WHEN @SapXep = 'gia_tang' THEN g.Gia END,
        CASE WHEN @SapXep = 'gia_giam' THEN g.Gia END DESC,
        CASE WHEN @SapXep = 'slot' THEN g.SlotCon END DESC, g.NgayTao DESC, g.Id DESC
    OFFSET (@Trang - 1) * 10 ROWS FETCH NEXT 10 ROWS ONLY;

    SELECT @Tong AS Tong, @Trang AS Trang, @SoTrang AS SoTrang;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_QT_Goi_Lay
    @NguoiThucHienId int, @Id int
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRANSACTION;
    EXEC dbo.sp_QT_KiemTraQuyen @NguoiThucHienId;

    -- Giữ phiên bản gói và các bảng con đồng nhất trong lúc đọc.
    SELECT Id, DanhMucId, Ma, Ten, TomTat, MoTa, Gia, SoSlot, SoSlotDangDung, NoiBat, HoatDong, PhienBan
    INTO #Goi FROM dbo.GOI_COMMISSION WITH (HOLDLOCK) WHERE Id = @Id AND DaXoa = 0;
    SELECT * FROM #Goi;
    SELECT t.Id, t.Ma, t.Ten, t.GiaThem, t.SoLuongToiDa, t.ThuTu, t.HoatDong
    FROM dbo.TUY_CHON AS t INNER JOIN #Goi AS g ON g.Id = t.GoiId
    WHERE t.DaXoa = 0 ORDER BY t.ThuTu, t.Id;
    SELECT a.Id, a.TenTep, a.MoTaAnh, a.TacGia, a.ThuTu, a.TaiLen
    FROM dbo.ANH_PORTFOLIO AS a INNER JOIN #Goi AS g ON g.Id = a.GoiId ORDER BY a.ThuTu, a.Id;

    COMMIT TRANSACTION;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_QT_Goi_Luu
    @NguoiThucHienId int, @Id int = NULL, @PhienBan int = NULL, @DanhMucId int,
    @Ma varchar(60), @Ten nvarchar(120), @TomTat nvarchar(240), @MoTa nvarchar(4000),
    @Gia decimal(18,0), @SoSlot int, @NoiBat bit, @HoatDong bit,
    @TuyChon dbo.TuyChonQuanTri READONLY, @Anh dbo.AnhQuanTri READONLY
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRANSACTION;

    DECLARE @VaiTro varchar(10), @ChiAdmin bit = CASE WHEN @Id IS NULL THEN 1 ELSE 0 END;
    EXEC dbo.sp_QT_KiemTraQuyen @NguoiThucHienId, @ChiAdmin, @VaiTro OUTPUT;

    IF NOT EXISTS (SELECT 1 FROM dbo.DANH_MUC WITH (UPDLOCK, HOLDLOCK)
        WHERE Id = @DanhMucId AND HoatDong = 1 AND DaXoa = 0)
        THROW 53006, N'Chọn danh mục đang hoạt động.', 1;

    DECLARE @HienTai int, @GiaHienTai decimal(18,0), @SlotDangDung int = 0;
    IF @Id IS NOT NULL
    BEGIN
        SELECT @HienTai = PhienBan, @GiaHienTai = Gia, @SlotDangDung = SoSlotDangDung
        FROM dbo.GOI_COMMISSION WITH (UPDLOCK, HOLDLOCK) WHERE Id = @Id AND DaXoa = 0;
        IF @HienTai IS NULL THROW 53002, N'Không tìm thấy bản ghi.', 1;
        IF @PhienBan IS NULL OR @HienTai <> @PhienBan
            THROW 53004, N'Dữ liệu vừa được người khác cập nhật, hãy tải lại.', 1;
    END;

    IF @VaiTro = 'staff' AND (@Gia IS NULL OR @Gia <> @GiaHienTai OR EXISTS (
        SELECT 1 FROM @TuyChon AS x
        LEFT JOIN dbo.TUY_CHON AS t ON t.Id = x.Id AND t.GoiId = @Id AND t.DaXoa = 0
        WHERE (x.Id IS NULL AND x.GiaThem <> 0) OR (x.Id IS NOT NULL AND x.GiaThem <> t.GiaThem)
    ))
        THROW 53001, N'Bạn không có quyền thực hiện thao tác này.', 1;

    IF @SoSlot IS NULL OR @SoSlot < @SlotDangDung
        THROW 53007, N'Số slot không được nhỏ hơn số slot đang dùng.', 1;

    IF LEN(@Ma) = 0 OR @Ma COLLATE Latin1_General_100_BIN2 LIKE '%[^a-z0-9-]%'
        OR LEN(LTRIM(@Ten)) = 0 OR LEN(LTRIM(@MoTa)) = 0
        OR @Gia NOT BETWEEN 0 AND 1000000000000 OR @Gia IS NULL OR @Ma IS NULL OR @Ten IS NULL
        OR @TomTat IS NULL OR @MoTa IS NULL OR @NoiBat IS NULL OR @HoatDong IS NULL
        OR EXISTS (SELECT 1 FROM @TuyChon AS x WHERE LEN(LTRIM(x.Ten)) = 0
            OR LEN(x.Ma) = 0 OR x.Ma COLLATE Latin1_General_100_BIN2 LIKE '%[^a-z0-9-]%'
            OR x.GiaThem NOT BETWEEN 0 AND 1000000000000 OR x.SoLuongToiDa NOT BETWEEN 1 AND 5
            OR (x.Id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.TUY_CHON AS t
                WHERE t.Id = x.Id AND t.GoiId = @Id AND t.Ma = x.Ma AND t.DaXoa = 0)))
        OR EXISTS (SELECT Id FROM @TuyChon WHERE Id IS NOT NULL GROUP BY Id HAVING COUNT(*) > 1)
        THROW 53008, N'Thông tin danh mục, gói hoặc tùy chọn không hợp lệ.', 1;

    IF EXISTS (SELECT 1 FROM dbo.GOI_COMMISSION WITH (UPDLOCK, HOLDLOCK)
        WHERE Ma = @Ma AND (@Id IS NULL OR Id <> @Id))
        OR EXISTS (SELECT Ma FROM @TuyChon GROUP BY Ma HAVING COUNT(*) > 1)
        OR EXISTS (SELECT 1 FROM @TuyChon AS x INNER JOIN dbo.TUY_CHON AS t ON t.GoiId = @Id AND t.Ma = x.Ma
            WHERE x.Id IS NULL)
        THROW 53003, N'Mã đã được sử dụng.', 1;

    IF (SELECT COUNT(*) FROM @Anh) > 6
        OR EXISTS (SELECT 1 FROM @Anh AS x WHERE LEN(LTRIM(x.MoTaAnh)) = 0
            OR (x.Id IS NULL AND (DATALENGTH(x.TenTep) <> 40
                OR x.TenTep COLLATE Latin1_General_100_BIN2 <> COALESCE(
                    LOWER(CONVERT(varchar(36), TRY_CONVERT(uniqueidentifier, LEFT(x.TenTep, 36)))) + '.jpg', '')
                OR EXISTS (SELECT 1 FROM dbo.ANH_PORTFOLIO WHERE TenTep = x.TenTep AND TaiLen = 1)))
            OR (x.Id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.ANH_PORTFOLIO AS a
                WHERE a.Id = x.Id AND a.GoiId = @Id AND a.TenTep = x.TenTep)))
        OR EXISTS (SELECT Id FROM @Anh WHERE Id IS NOT NULL GROUP BY Id HAVING COUNT(*) > 1)
        OR EXISTS (SELECT TenTep FROM @Anh GROUP BY TenTep HAVING COUNT(*) > 1)
        THROW 53009, N'Thông tin ảnh portfolio không hợp lệ hoặc vượt quá 6 ảnh.', 1;

    IF @Id IS NULL
    BEGIN
        INSERT dbo.GOI_COMMISSION (DanhMucId, Ma, Ten, TomTat, MoTa, Gia, SoSlot, NoiBat, HoatDong)
        VALUES (@DanhMucId, @Ma, @Ten, @TomTat, @MoTa, @Gia, @SoSlot, @NoiBat, @HoatDong);
        SET @Id = CONVERT(int, SCOPE_IDENTITY());
    END
    ELSE
        UPDATE dbo.GOI_COMMISSION SET DanhMucId = @DanhMucId, Ma = @Ma, Ten = @Ten, TomTat = @TomTat,
            MoTa = @MoTa, Gia = @Gia, SoSlot = @SoSlot, NoiBat = @NoiBat, HoatDong = @HoatDong,
            PhienBan = PhienBan + 1, NgayCapNhat = SYSUTCDATETIME()
        WHERE Id = @Id;

    UPDATE t SET Ten = x.Ten, GiaThem = x.GiaThem, SoLuongToiDa = x.SoLuongToiDa, ThuTu = x.ThuTu, HoatDong = x.HoatDong
    FROM dbo.TUY_CHON AS t INNER JOIN @TuyChon AS x ON x.Id = t.Id WHERE t.GoiId = @Id;
    INSERT dbo.TUY_CHON (GoiId, Ma, Ten, GiaThem, SoLuongToiDa, ThuTu, HoatDong)
    SELECT @Id, Ma, Ten, GiaThem, SoLuongToiDa, ThuTu, HoatDong FROM @TuyChon WHERE Id IS NULL;

    DECLARE @AnhGo table (TenTep varchar(160), TaiLen bit);
    DELETE a OUTPUT deleted.TenTep, deleted.TaiLen INTO @AnhGo
    FROM dbo.ANH_PORTFOLIO AS a
    WHERE a.GoiId = @Id AND NOT EXISTS (SELECT 1 FROM @Anh AS x WHERE x.Id = a.Id);

    UPDATE a SET MoTaAnh = x.MoTaAnh, TacGia = x.TacGia, ThuTu = x.ThuTu
    FROM dbo.ANH_PORTFOLIO AS a INNER JOIN @Anh AS x ON x.Id = a.Id WHERE a.GoiId = @Id;
    INSERT dbo.ANH_PORTFOLIO (GoiId, TenTep, MoTaAnh, TacGia, ThuTu, TaiLen)
    SELECT @Id, TenTep, MoTaAnh, COALESCE(NULLIF(LTRIM(RTRIM(TacGia)), N''), N'NaSmith'), ThuTu, 1
    FROM @Anh WHERE Id IS NULL;

    COMMIT TRANSACTION;
    SELECT @Id AS Id;
    SELECT TenTep FROM @AnhGo WHERE TaiLen = 1;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_QT_Goi_Xoa
    @NguoiThucHienId int, @Id int, @PhienBan int
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRANSACTION;
    EXEC dbo.sp_QT_KiemTraQuyen @NguoiThucHienId, @ChiAdmin = 1;

    UPDATE dbo.GOI_COMMISSION SET DaXoa = 1, HoatDong = 0, PhienBan = PhienBan + 1, NgayCapNhat = SYSUTCDATETIME()
    WHERE Id = @Id AND DaXoa = 0 AND PhienBan = @PhienBan;
    IF @@ROWCOUNT = 0
    BEGIN
        IF NOT EXISTS (SELECT 1 FROM dbo.GOI_COMMISSION WHERE Id = @Id AND DaXoa = 0)
            THROW 53002, N'Không tìm thấy bản ghi.', 1;
        THROW 53004, N'Dữ liệu vừa được người khác cập nhật, hãy tải lại.', 1;
    END;

    COMMIT TRANSACTION;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_QT_TongQuan
    @NguoiThucHienId int
AS
BEGIN
    SET NOCOUNT ON;
    EXEC dbo.sp_QT_KiemTraQuyen @NguoiThucHienId;

    SELECT (SELECT COUNT(*) FROM dbo.DANH_MUC WHERE DaXoa = 0) AS SoDanhMuc,
        COUNT(*) AS SoGoiHienThi,
        COUNT(CASE WHEN g.SoSlot > g.SoSlotDangDung THEN 1 END) AS SoGoiDangNhan,
        COALESCE(SUM(CONVERT(bigint, g.SoSlot - g.SoSlotDangDung)), 0) AS SlotCon,
        (SELECT COUNT(*) FROM dbo.DON_COMMISSION WHERE TrangThai = 'cho_xac_nhan' AND LuuTru = 0) AS DonChoXacNhan,
        (SELECT COUNT(*) FROM dbo.DON_COMMISSION
            WHERE TrangThai IN ('dang_phac_thao', 'dang_hoan_thien') AND LuuTru = 0) AS DonDangVe
    FROM dbo.GOI_COMMISSION AS g INNER JOIN dbo.DANH_MUC AS d ON d.Id = g.DanhMucId
    WHERE g.HoatDong = 1 AND g.DaXoa = 0 AND d.HoatDong = 1 AND d.DaXoa = 0;

    SELECT TOP (5) don.Ma, t.HoTen, don.TrangThai, don.TongTien
    FROM dbo.DON_COMMISSION AS don INNER JOIN dbo.TAI_KHOAN AS t ON t.Id = don.TaiKhoanId
    WHERE don.LuuTru = 0 ORDER BY don.NgayTao DESC, don.Id DESC;
END;
GO
