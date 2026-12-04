USE [CommissionNaSmith];
GO

CREATE OR ALTER PROCEDURE dbo.sp_QT_TaiKhoan_KiemTraQuyen
    @NguoiThucHienId int, @SoAdminHoatDong int = NULL OUTPUT, @Ghi bit = 0
AS
BEGIN
    SET NOCOUNT ON;

    -- Khóa cùng một dải khóa trước khi đọc người thao tác hoặc tài khoản đích.
    IF @Ghi = 1
        SELECT @SoAdminHoatDong = COUNT(*) FROM dbo.TAI_KHOAN
            WITH (UPDLOCK, HOLDLOCK, INDEX(IX_TAI_KHOAN_VaiTro_TrangThai))
            WHERE VaiTro = 'admin' AND DaXoa = 0 AND HoatDong = 1;

    IF NOT EXISTS (SELECT 1 FROM dbo.TAI_KHOAN WITH (HOLDLOCK)
        WHERE Id = @NguoiThucHienId AND VaiTro = 'admin' AND DaXoa = 0 AND HoatDong = 1)
        THROW 55001, N'Chỉ quản trị viên đang hoạt động được quản lý tài khoản.', 1;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_QT_TaiKhoan_DanhSach
    @NguoiThucHienId int, @TuKhoa nvarchar(254) = N'', @VaiTro varchar(10) = '',
    @TrangThai varchar(12) = '', @SapXep varchar(12) = 'moi', @Trang int = 1
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRANSACTION;
    DECLARE @SoAdmin int;
    EXEC dbo.sp_QT_TaiKhoan_KiemTraQuyen @NguoiThucHienId;
    SELECT @SoAdmin = COUNT(*) FROM dbo.TAI_KHOAN WHERE VaiTro = 'admin' AND DaXoa = 0 AND HoatDong = 1;

    SELECT Id, HoTen, Email, DienThoai, VaiTro, HoatDong, DaXoa, NgayTao
    INTO #TaiKhoan
    FROM dbo.TAI_KHOAN
    WHERE ((@TrangThai = 'da_xoa' AND DaXoa = 1) OR
        (DaXoa = 0 AND (COALESCE(@TrangThai, '') = '' OR
            (@TrangThai = 'hoat_dong' AND HoatDong = 1) OR (@TrangThai = 'khoa' AND HoatDong = 0))))
        AND (COALESCE(@VaiTro, '') = '' OR VaiTro = @VaiTro)
        AND (COALESCE(@TuKhoa, N'') = N'' OR CHARINDEX(@TuKhoa, HoTen) > 0
            OR CHARINDEX(LOWER(@TuKhoa), Email) > 0 OR CHARINDEX(@TuKhoa, DienThoai) > 0);

    DECLARE @Tong int = (SELECT COUNT(*) FROM #TaiKhoan);
    DECLARE @SoTrang int = CASE WHEN @Tong = 0 THEN 1 ELSE (@Tong - 1) / 10 + 1 END;
    SET @Trang = CASE WHEN @Trang > @SoTrang THEN @SoTrang WHEN COALESCE(@Trang, 0) < 1 THEN 1 ELSE @Trang END;

    SELECT t.*, dem.SoDon, dem.SoDonMo, @SoAdmin AS SoAdminHoatDong
    FROM (
        SELECT Id, HoTen, Email, DienThoai, VaiTro, HoatDong, DaXoa, NgayTao,
            ROW_NUMBER() OVER (ORDER BY CASE WHEN @SapXep = 'ten' THEN HoTen END,
                CASE WHEN @SapXep = 'cu' THEN NgayTao END, NgayTao DESC, Id DESC) AS ThuTu
        FROM #TaiKhoan
    ) AS t
    CROSS APPLY (
        SELECT COUNT(*) AS SoDon, COUNT(CASE WHEN TrangThai IN (
            'cho_xac_nhan', 'cho_dat_coc', 'dang_phac_thao', 'cho_duyet_phac_thao',
            'dang_hoan_thien', 'cho_thanh_toan') THEN 1 END) AS SoDonMo
        FROM dbo.DON_COMMISSION WHERE TaiKhoanId = t.Id
    ) AS dem
    WHERE t.ThuTu BETWEEN (@Trang - 1) * 10 + 1 AND CONVERT(bigint, @Trang) * 10
    ORDER BY t.ThuTu;

    SELECT @Tong AS Tong, @Trang AS Trang, @SoTrang AS SoTrang;
    COMMIT TRANSACTION;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_QT_TaiKhoan_Lay
    @NguoiThucHienId int, @Id int
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRANSACTION;
    EXEC dbo.sp_QT_TaiKhoan_KiemTraQuyen @NguoiThucHienId;

    SELECT t.Id, t.HoTen, t.Email, t.DienThoai, t.VaiTro, t.HoatDong, t.DaXoa, t.NgayTao, t.PhienBanHoSo,
        (SELECT COUNT(*) FROM dbo.TAI_KHOAN WHERE VaiTro = 'admin' AND DaXoa = 0 AND HoatDong = 1) AS SoAdminHoatDong,
        dem.SoDon, dem.SoDonMo
    FROM dbo.TAI_KHOAN AS t
    CROSS APPLY (
        SELECT COUNT(*) AS SoDon, COUNT(CASE WHEN TrangThai IN (
            'cho_xac_nhan', 'cho_dat_coc', 'dang_phac_thao', 'cho_duyet_phac_thao',
            'dang_hoan_thien', 'cho_thanh_toan') THEN 1 END) AS SoDonMo
        FROM dbo.DON_COMMISSION WHERE TaiKhoanId = t.Id
    ) AS dem
    WHERE t.Id = @Id;
    IF @@ROWCOUNT = 0 THROW 55002, N'Không tìm thấy tài khoản.', 1;
    COMMIT TRANSACTION;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_QT_TaiKhoan_KiemTraHoSo
    @NguoiThucHienId int, @Id int, @HoTen nvarchar(100), @Email nvarchar(254), @DienThoai varchar(10), @VaiTro varchar(10)
AS
BEGIN
    SET NOCOUNT ON;
    EXEC dbo.sp_QT_TaiKhoan_KiemTraQuyen @NguoiThucHienId;

    IF @HoTen IS NULL OR LEN(LTRIM(RTRIM(@HoTen))) < 2
        OR @Email IS NULL OR @Email NOT LIKE N'_%@_%._%' OR @Email LIKE N'% %'
        OR @DienThoai IS NULL OR LEN(@DienThoai) <> 10 OR @DienThoai NOT LIKE '0%'
        OR @DienThoai COLLATE Latin1_General_100_BIN2 LIKE '%[^0-9]%'
        OR @VaiTro IS NULL OR DATALENGTH(@VaiTro) <> LEN(@VaiTro)
        OR @VaiTro COLLATE Latin1_General_100_BIN2 NOT IN ('khach', 'staff', 'admin')
        THROW 55006, N'Thông tin tài khoản hoặc mật khẩu đã băm không hợp lệ.', 1;

    -- Tra theo khóa duy nhất, giữ cả khoảng khóa chưa có bản ghi.
    IF EXISTS (SELECT 1 FROM dbo.TAI_KHOAN WITH (UPDLOCK, HOLDLOCK)
        WHERE Email = @Email AND (@Id IS NULL OR Id <> @Id))
        THROW 55004, N'Email đã được sử dụng.', 1;
    IF EXISTS (SELECT 1 FROM dbo.TAI_KHOAN WITH (UPDLOCK, HOLDLOCK)
        WHERE DienThoai = @DienThoai AND (@Id IS NULL OR Id <> @Id))
        THROW 55005, N'Số điện thoại đã được sử dụng.', 1;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_QT_TaiKhoan_KiemTraBanGhi
    @NguoiThucHienId int, @Id int, @PhienBanHoSo binary(8), @VaiTro varchar(10) OUTPUT, @HoatDong bit OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    EXEC dbo.sp_QT_TaiKhoan_KiemTraQuyen @NguoiThucHienId;

    DECLARE @PhienBanHienTai binary(8);
    SELECT @PhienBanHienTai = PhienBanHoSo, @VaiTro = VaiTro, @HoatDong = HoatDong
    FROM dbo.TAI_KHOAN WITH (XLOCK, HOLDLOCK, INDEX(PK_TAI_KHOAN)) WHERE Id = @Id AND DaXoa = 0;

    IF @PhienBanHienTai IS NULL THROW 55002, N'Không tìm thấy tài khoản.', 1;
    IF @PhienBanHoSo IS NULL OR @PhienBanHienTai <> @PhienBanHoSo
        THROW 55003, N'Dữ liệu vừa được người khác cập nhật, hãy tải lại.', 1;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_QT_TaiKhoan_BaoVeAdmin
    @Id int, @NguoiThucHienId int, @VaiTroCu varchar(10), @HoatDongCu bit,
    @VaiTroMoi varchar(10), @HoatDongMoi bit, @SoAdminHoatDong int
AS
BEGIN
    SET NOCOUNT ON;
    EXEC dbo.sp_QT_TaiKhoan_KiemTraQuyen @NguoiThucHienId;

    IF @VaiTroMoi = 'admin' AND @HoatDongMoi = 1 RETURN;
    IF @VaiTroCu = 'admin' AND @HoatDongCu = 1 AND @SoAdminHoatDong <= 1
        THROW 55008, N'Phải giữ ít nhất một quản trị viên đang hoạt động.', 1;
    IF @Id = @NguoiThucHienId
        THROW 55007, N'Bạn không thể tự khóa, tự xóa hoặc tự hạ vai trò.', 1;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_QT_TaiKhoan_Them
    @NguoiThucHienId int, @HoTen nvarchar(100), @Email nvarchar(254), @DienThoai varchar(10),
    @VaiTro varchar(10), @MatKhauBam varchar(100)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRANSACTION;
    EXEC dbo.sp_QT_TaiKhoan_KiemTraQuyen @NguoiThucHienId, @Ghi = 1;
    SET @HoTen = LTRIM(RTRIM(@HoTen));
    SET @Email = LOWER(LTRIM(RTRIM(@Email)));
    IF @MatKhauBam IS NULL OR LEN(@MatKhauBam) <> 60 OR @MatKhauBam NOT LIKE '$2[aby]$11$%'
        THROW 55006, N'Thông tin tài khoản hoặc mật khẩu đã băm không hợp lệ.', 1;
    EXEC dbo.sp_QT_TaiKhoan_KiemTraHoSo @NguoiThucHienId, NULL, @HoTen, @Email, @DienThoai, @VaiTro;

    INSERT dbo.TAI_KHOAN (HoTen, Email, DienThoai, VaiTro, MatKhauBam)
    VALUES (@HoTen, @Email, @DienThoai, @VaiTro, @MatKhauBam);
    COMMIT TRANSACTION;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_QT_TaiKhoan_Sua
    @NguoiThucHienId int, @Id int, @PhienBanHoSo binary(8), @HoTen nvarchar(100),
    @Email nvarchar(254), @DienThoai varchar(10), @VaiTro varchar(10), @HoatDong bit
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRANSACTION;
    DECLARE @SoAdmin int, @VaiTroCu varchar(10), @HoatDongCu bit;
    EXEC dbo.sp_QT_TaiKhoan_KiemTraQuyen @NguoiThucHienId, @SoAdmin OUTPUT, @Ghi = 1;
    EXEC dbo.sp_QT_TaiKhoan_KiemTraBanGhi @NguoiThucHienId, @Id, @PhienBanHoSo, @VaiTroCu OUTPUT, @HoatDongCu OUTPUT;
    SET @HoTen = LTRIM(RTRIM(@HoTen));
    SET @Email = LOWER(LTRIM(RTRIM(@Email)));
    IF @HoatDong IS NULL
        THROW 55006, N'Thông tin tài khoản hoặc mật khẩu đã băm không hợp lệ.', 1;
    EXEC dbo.sp_QT_TaiKhoan_KiemTraHoSo @NguoiThucHienId, @Id, @HoTen, @Email, @DienThoai, @VaiTro;
    EXEC dbo.sp_QT_TaiKhoan_BaoVeAdmin @Id, @NguoiThucHienId, @VaiTroCu, @HoatDongCu, @VaiTro, @HoatDong, @SoAdmin;

    UPDATE dbo.TAI_KHOAN SET HoTen = @HoTen, Email = @Email, DienThoai = @DienThoai,
        VaiTro = @VaiTro, HoatDong = @HoatDong, NgayCapNhat = SYSUTCDATETIME(),
        PhienBanXacThuc = PhienBanXacThuc + CASE WHEN @VaiTroCu <> @VaiTro OR @HoatDongCu <> @HoatDong THEN 1 ELSE 0 END
    WHERE Id = @Id;
    COMMIT TRANSACTION;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_QT_TaiKhoan_DatMatKhau
    @NguoiThucHienId int, @Id int, @PhienBanHoSo binary(8), @MatKhauBam varchar(100)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRANSACTION;
    DECLARE @VaiTro varchar(10), @HoatDong bit;
    EXEC dbo.sp_QT_TaiKhoan_KiemTraQuyen @NguoiThucHienId, @Ghi = 1;
    EXEC dbo.sp_QT_TaiKhoan_KiemTraBanGhi @NguoiThucHienId, @Id, @PhienBanHoSo, @VaiTro OUTPUT, @HoatDong OUTPUT;
    IF @MatKhauBam IS NULL OR LEN(@MatKhauBam) <> 60 OR @MatKhauBam NOT LIKE '$2[aby]$11$%'
        THROW 55006, N'Thông tin tài khoản hoặc mật khẩu đã băm không hợp lệ.', 1;

    UPDATE dbo.TAI_KHOAN SET MatKhauBam = @MatKhauBam, NgayCapNhat = SYSUTCDATETIME(),
        PhienBanXacThuc = PhienBanXacThuc + 1 WHERE Id = @Id;
    COMMIT TRANSACTION;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_QT_TaiKhoan_KhoaMo
    @NguoiThucHienId int, @Id int, @PhienBanHoSo binary(8), @HoatDong bit
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRANSACTION;
    DECLARE @SoAdmin int, @VaiTro varchar(10), @HoatDongCu bit;
    EXEC dbo.sp_QT_TaiKhoan_KiemTraQuyen @NguoiThucHienId, @SoAdmin OUTPUT, @Ghi = 1;
    EXEC dbo.sp_QT_TaiKhoan_KiemTraBanGhi @NguoiThucHienId, @Id, @PhienBanHoSo, @VaiTro OUTPUT, @HoatDongCu OUTPUT;
    IF @HoatDong IS NULL
        THROW 55006, N'Thông tin tài khoản hoặc mật khẩu đã băm không hợp lệ.', 1;
    EXEC dbo.sp_QT_TaiKhoan_BaoVeAdmin @Id, @NguoiThucHienId, @VaiTro, @HoatDongCu, @VaiTro, @HoatDong, @SoAdmin;

    UPDATE dbo.TAI_KHOAN SET HoatDong = @HoatDong, NgayCapNhat = SYSUTCDATETIME(),
        PhienBanXacThuc = PhienBanXacThuc + 1 WHERE Id = @Id AND HoatDong <> @HoatDong;
    COMMIT TRANSACTION;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_QT_TaiKhoan_Xoa
    @NguoiThucHienId int, @Id int, @PhienBanHoSo binary(8)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRANSACTION;
    DECLARE @SoAdmin int, @VaiTro varchar(10), @HoatDong bit;
    EXEC dbo.sp_QT_TaiKhoan_KiemTraQuyen @NguoiThucHienId, @SoAdmin OUTPUT, @Ghi = 1;
    EXEC dbo.sp_QT_TaiKhoan_KiemTraBanGhi @NguoiThucHienId, @Id, @PhienBanHoSo, @VaiTro OUTPUT, @HoatDong OUTPUT;
    EXEC dbo.sp_QT_TaiKhoan_BaoVeAdmin @Id, @NguoiThucHienId, @VaiTro, @HoatDong, @VaiTro, 0, @SoAdmin;

    IF EXISTS (SELECT 1 FROM dbo.DON_COMMISSION WITH (UPDLOCK, HOLDLOCK) WHERE TaiKhoanId = @Id
        AND TrangThai IN ('cho_xac_nhan', 'cho_dat_coc', 'dang_phac_thao', 'cho_duyet_phac_thao',
            'dang_hoan_thien', 'cho_thanh_toan'))
        THROW 55009, N'Tài khoản còn đơn đang mở. Hãy khóa tài khoản thay thế.', 1;

    UPDATE dbo.TAI_KHOAN SET DaXoa = 1, HoatDong = 0, NgayCapNhat = SYSUTCDATETIME(),
        PhienBanXacThuc = PhienBanXacThuc + 1 WHERE Id = @Id;
    COMMIT TRANSACTION;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_QT_TongQuan
    @NguoiThucHienId int
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @VaiTro varchar(10);
    EXEC dbo.sp_QT_KiemTraQuyen @NguoiThucHienId, @VaiTro = @VaiTro OUTPUT;

    SELECT (SELECT COUNT(*) FROM dbo.DANH_MUC WHERE DaXoa = 0) AS SoDanhMuc,
        COUNT(*) AS SoGoiHienThi,
        COUNT(CASE WHEN g.SoSlot > g.SoSlotDangDung THEN 1 END) AS SoGoiDangNhan,
        COALESCE(SUM(CONVERT(bigint, g.SoSlot - g.SoSlotDangDung)), 0) AS SlotCon,
        (SELECT COUNT(*) FROM dbo.DON_COMMISSION WHERE TrangThai = 'cho_xac_nhan' AND LuuTru = 0) AS DonChoXacNhan,
        (SELECT COUNT(*) FROM dbo.DON_COMMISSION
            WHERE TrangThai IN ('dang_phac_thao', 'dang_hoan_thien') AND LuuTru = 0) AS DonDangVe,
        CASE WHEN @VaiTro = 'admin' THEN
            (SELECT COUNT(*) FROM dbo.TAI_KHOAN WHERE VaiTro = 'khach' AND DaXoa = 0)
        END AS SoTaiKhoanKhach
    FROM dbo.GOI_COMMISSION AS g INNER JOIN dbo.DANH_MUC AS d ON d.Id = g.DanhMucId
    WHERE g.HoatDong = 1 AND g.DaXoa = 0 AND d.HoatDong = 1 AND d.DaXoa = 0;

    SELECT TOP (5) don.Ma, t.HoTen, don.TrangThai, don.TongTien
    FROM dbo.DON_COMMISSION AS don INNER JOIN dbo.TAI_KHOAN AS t ON t.Id = don.TaiKhoanId
    WHERE don.LuuTru = 0 ORDER BY don.NgayTao DESC, don.Id DESC;
END;
GO
