USE [CommissionNaSmith];
GO

CREATE OR ALTER PROCEDURE dbo.sp_DanhGia_CongKhai
    @GoiId int = NULL,
    @SoLuong int = 6
AS
BEGIN
    SET NOCOUNT ON;
    SET @SoLuong = CASE WHEN @SoLuong BETWEEN 1 AND 12 THEN @SoLuong ELSE 6 END;

    SELECT TOP (@SoLuong) d.GoiId, g.Ten AS TenGoi, d.TenHienThi, d.SoSao, d.NoiDung, d.Nguon
    FROM dbo.DANH_GIA AS d
    INNER JOIN dbo.GOI_COMMISSION AS g ON g.Id = d.GoiId
    INNER JOIN dbo.DANH_MUC AS m ON m.Id = g.DanhMucId
    WHERE d.TrangThai = 'da_duyet' AND d.DaXoa = 0 AND (@GoiId IS NULL OR d.GoiId = @GoiId)
        AND g.HoatDong = 1 AND g.DaXoa = 0 AND m.HoatDong = 1 AND m.DaXoa = 0
    ORDER BY CASE WHEN d.Nguon = 'mau' THEN 1 ELSE 0 END, d.DuyetLuc DESC, d.Id DESC;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_DanhGia_CuaToi
    @TaiKhoanId int,
    @Ma varchar(8)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @DonId int;
    SELECT @DonId = Id FROM dbo.DON_COMMISSION WHERE Ma = @Ma AND TaiKhoanId = @TaiKhoanId
        AND TrangThai = 'da_giao' AND LuuTru = 0
        AND EXISTS (SELECT 1 FROM dbo.TAI_KHOAN WHERE Id = @TaiKhoanId AND VaiTro = 'khach' AND HoatDong = 1 AND DaXoa = 0);

    SELECT Ma, TieuDe FROM dbo.DON_COMMISSION WHERE Id = @DonId;
    SELECT x.GoiId, x.TenGoi, d.Id AS DanhGiaId, d.TrangThai, d.DaXoa, d.SoSao
    FROM (SELECT GoiId, MIN(TenGoi) AS TenGoi, MIN(STT) AS ThuTu
        FROM dbo.CHI_TIET_DON WHERE DonId = @DonId GROUP BY GoiId) AS x
    LEFT JOIN dbo.DANH_GIA AS d ON d.DonId = @DonId AND d.GoiId = x.GoiId
    ORDER BY x.ThuTu;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_DanhGia_KhachTao
    @TaiKhoanId int,
    @Ma varchar(8),
    @GoiId int,
    @TenHienThi nvarchar(80),
    @SoSao tinyint,
    @NoiDung nvarchar(1000)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRANSACTION;

    IF NOT EXISTS (SELECT 1 FROM dbo.TAI_KHOAN WITH (HOLDLOCK)
        WHERE Id = @TaiKhoanId AND VaiTro = 'khach' AND HoatDong = 1 AND DaXoa = 0)
        THROW 57001, N'Tài khoản không có quyền gửi đánh giá.', 1;

    DECLARE @DonId int;
    SELECT @DonId = Id FROM dbo.DON_COMMISSION WITH (UPDLOCK, HOLDLOCK)
    WHERE Ma = @Ma AND TaiKhoanId = @TaiKhoanId AND TrangThai = 'da_giao' AND LuuTru = 0;
    IF @DonId IS NULL THROW 57002, N'Không tìm thấy đơn đã giao của khách.', 1;

    IF NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_DON WHERE DonId = @DonId AND GoiId = @GoiId)
        THROW 57004, N'Gói không thuộc đơn commission.', 1;
    IF EXISTS (SELECT 1 FROM dbo.DANH_GIA WHERE DonId = @DonId AND GoiId = @GoiId)
        THROW 57005, N'Khách đã đánh giá gói này trong đơn.', 1;

    SET @TenHienThi = LTRIM(RTRIM(@TenHienThi));
    SET @NoiDung = LTRIM(RTRIM(@NoiDung));
    IF ISNULL(LEN(@TenHienThi), 0) < 1 OR ISNULL(LEN(@NoiDung), 0) < 10 OR ISNULL(@SoSao, 0) NOT BETWEEN 1 AND 5
        THROW 57004, N'Đánh giá cần có tên hiển thị, điểm và nội dung.', 1;

    INSERT dbo.DANH_GIA (GoiId, DonId, NguoiTaoId, TenHienThi, SoSao, NoiDung, Nguon)
    VALUES (@GoiId, @DonId, @TaiKhoanId, @TenHienThi, @SoSao, @NoiDung, 'khach');
    COMMIT TRANSACTION;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_QT_DanhGia_Quyen
    @NguoiThucHienId int,
    @ChiAdmin bit = 0
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM dbo.TAI_KHOAN WITH (HOLDLOCK)
        WHERE Id = @NguoiThucHienId AND HoatDong = 1 AND DaXoa = 0
            AND (VaiTro = 'admin' OR (@ChiAdmin = 0 AND VaiTro = 'staff')))
        THROW 57001, N'Không có quyền thực hiện thao tác trên đánh giá.', 1;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_QT_DanhGia_DanhSach
    @NguoiThucHienId int,
    @Tim nvarchar(120),
    @TrangThai varchar(10),
    @Trang int
AS
BEGIN
    SET NOCOUNT ON;
    EXEC dbo.sp_QT_DanhGia_Quyen @NguoiThucHienId;

    DECLARE @Mau nvarchar(242) = N'%' + REPLACE(REPLACE(REPLACE(REPLACE(@Tim, N'~', N'~~'),
        N'%', N'~%'), N'_', N'~_'), N'[', N'~[') + N'%';
    SELECT d.Id, d.TenHienThi, d.SoSao, d.NoiDung, d.Nguon, d.TrangThai, d.DaXoa, d.NgayTao, g.Ten AS TenGoi
    INTO #KetQua
    FROM dbo.DANH_GIA AS d INNER JOIN dbo.GOI_COMMISSION AS g ON g.Id = d.GoiId
    WHERE ((@TrangThai = 'da_xoa' AND d.DaXoa = 1)
        OR (d.DaXoa = 0 AND (@TrangThai IS NULL OR d.TrangThai = @TrangThai)))
        AND (@Tim IS NULL OR d.TenHienThi LIKE @Mau ESCAPE N'~' OR g.Ten LIKE @Mau ESCAPE N'~'
            OR d.NoiDung LIKE @Mau ESCAPE N'~');

    DECLARE @Tong int = (SELECT COUNT(*) FROM #KetQua);
    SET @Trang = CASE WHEN ISNULL(@Trang, 0) < 1 OR @Tong = 0 THEN 1
        WHEN @Trang > (@Tong + 9) / 10 THEN (@Tong + 9) / 10 ELSE @Trang END;
    SELECT * FROM #KetQua ORDER BY NgayTao DESC, Id DESC
    OFFSET (@Trang - 1) * 10 ROWS FETCH NEXT 10 ROWS ONLY;
    SELECT @Tong AS Tong, @Trang AS Trang;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_QT_DanhGia_Lay
    @NguoiThucHienId int,
    @Id int = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF @Id IS NULL
    BEGIN
        EXEC dbo.sp_QT_DanhGia_Quyen @NguoiThucHienId, @ChiAdmin = 1;
        SELECT g.Id, CONCAT(m.Ten, N' · ', g.Ten) AS Ten
        FROM dbo.GOI_COMMISSION AS g INNER JOIN dbo.DANH_MUC AS m ON m.Id = g.DanhMucId
        WHERE g.HoatDong = 1 AND g.DaXoa = 0 AND m.HoatDong = 1 AND m.DaXoa = 0
        ORDER BY m.Ten, g.Ten, g.Id;
        RETURN;
    END;

    EXEC dbo.sp_QT_DanhGia_Quyen @NguoiThucHienId;
    SELECT d.Id, d.TenHienThi, d.SoSao, d.NoiDung, d.Nguon, d.TrangThai, d.DaXoa, d.PhienBan,
        d.NgayTao, g.Ten AS TenGoi, h.Ma AS MaDon, a.HoTen AS NguoiSua, d.NgayCapNhat
    FROM dbo.DANH_GIA AS d INNER JOIN dbo.GOI_COMMISSION AS g ON g.Id = d.GoiId
    LEFT JOIN dbo.DON_COMMISSION AS h ON h.Id = d.DonId
    LEFT JOIN dbo.TAI_KHOAN AS a ON a.Id = d.NguoiSuaId
    WHERE d.Id = @Id;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_QT_DanhGia_Ghi
    @NguoiThucHienId int,
    @ThaoTac varchar(5),
    @Id int = NULL,
    @PhienBan int = NULL,
    @GoiId int = NULL,
    @TenHienThi nvarchar(80) = NULL,
    @SoSao tinyint = NULL,
    @NoiDung nvarchar(1000) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRANSACTION;

    IF @ThaoTac IS NULL OR @ThaoTac NOT IN ('luu', 'duyet', 'an', 'xoa')
        THROW 57004, N'Thao tác không hợp lệ.', 1;
    DECLARE @ChiAdmin bit = CASE WHEN @ThaoTac IN ('luu', 'xoa') THEN 1 ELSE 0 END;
    EXEC dbo.sp_QT_DanhGia_Quyen @NguoiThucHienId, @ChiAdmin;

    IF @ThaoTac = 'luu'
    BEGIN
        SET @TenHienThi = LTRIM(RTRIM(@TenHienThi));
        SET @NoiDung = LTRIM(RTRIM(@NoiDung));
        IF ISNULL(LEN(@TenHienThi), 0) < 1 OR ISNULL(LEN(@NoiDung), 0) < 10 OR ISNULL(@SoSao, 0) NOT BETWEEN 1 AND 5
            THROW 57004, N'Đánh giá cần có tên hiển thị, điểm và nội dung.', 1;
    END;

    IF @ThaoTac = 'luu' AND @Id IS NULL
    BEGIN
        IF NOT EXISTS (SELECT 1 FROM dbo.GOI_COMMISSION AS g WITH (HOLDLOCK)
            INNER JOIN dbo.DANH_MUC AS m WITH (HOLDLOCK) ON m.Id = g.DanhMucId
            WHERE g.Id = @GoiId AND g.HoatDong = 1 AND g.DaXoa = 0 AND m.HoatDong = 1 AND m.DaXoa = 0)
            THROW 57004, N'Chọn một gói đang công khai.', 1;
        INSERT dbo.DANH_GIA (GoiId, NguoiTaoId, TenHienThi, SoSao, NoiDung, Nguon)
        VALUES (@GoiId, @NguoiThucHienId, @TenHienThi, @SoSao, @NoiDung, 'admin');
    END
    ELSE
    BEGIN
        DECLARE @PhienBanHienTai int, @DaXoa bit;
        SELECT @PhienBanHienTai = PhienBan, @DaXoa = DaXoa
        FROM dbo.DANH_GIA WITH (UPDLOCK, HOLDLOCK) WHERE Id = @Id;
        IF @PhienBanHienTai IS NULL THROW 57002, N'Không tìm thấy đánh giá.', 1;
        IF @DaXoa = 1 OR @PhienBan IS NULL OR @PhienBan <> @PhienBanHienTai
            THROW 57003, N'Đánh giá đã thay đổi hoặc đã bị xóa.', 1;

        DECLARE @BayGio datetime2(7) = SYSUTCDATETIME();
        UPDATE dbo.DANH_GIA SET
            TenHienThi = CASE WHEN @ThaoTac = 'luu' THEN @TenHienThi ELSE TenHienThi END,
            SoSao = CASE WHEN @ThaoTac = 'luu' THEN @SoSao ELSE SoSao END,
            NoiDung = CASE WHEN @ThaoTac = 'luu' THEN @NoiDung ELSE NoiDung END,
            TrangThai = CASE @ThaoTac WHEN 'duyet' THEN 'da_duyet' WHEN 'an' THEN 'da_an' ELSE TrangThai END,
            DaXoa = CASE WHEN @ThaoTac = 'xoa' THEN 1 ELSE DaXoa END,
            DuyetLuc = CASE WHEN @ThaoTac = 'duyet' THEN @BayGio ELSE DuyetLuc END,
            NguoiSuaId = @NguoiThucHienId, PhienBan = PhienBan + 1, NgayCapNhat = @BayGio
        WHERE Id = @Id;
    END;

    COMMIT TRANSACTION;
END;
GO
