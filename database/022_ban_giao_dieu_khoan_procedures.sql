USE [CommissionNaSmith];
GO

CREATE OR ALTER PROCEDURE dbo.sp_Don_PhanHoiPhacThao
    @TaiKhoanId int, @Ma varchar(8), @PhienBan int, @Duyet bit, @GhiChu nvarchar(500)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRANSACTION;
    IF NOT EXISTS (SELECT 1 FROM dbo.TAI_KHOAN WITH (HOLDLOCK)
        WHERE Id = @TaiKhoanId AND VaiTro = 'khach' AND HoatDong = 1 AND DaXoa = 0)
        THROW 56002, N'Không tìm thấy đơn của khách.', 1;

    DECLARE @DonId int, @Cu varchar(24), @HienTai int, @ConLai int;
    SELECT @DonId = Id, @Cu = TrangThai, @HienTai = PhienBan, @ConLai = SoLuotSuaCon
    FROM dbo.DON_COMMISSION WITH (UPDLOCK, HOLDLOCK)
    WHERE TaiKhoanId = @TaiKhoanId AND Ma = @Ma AND LuuTru = 0;
    IF @DonId IS NULL THROW 56002, N'Không tìm thấy đơn của khách.', 1;
    IF @PhienBan IS NULL OR @HienTai <> @PhienBan OR @Cu <> 'cho_duyet_phac_thao'
        THROW 56003, N'Phác thảo hoặc trạng thái đơn đã thay đổi.', 1;

    SET @GhiChu = NULLIF(LTRIM(RTRIM(@GhiChu)), N'');
    IF @Duyet IS NULL OR (@Duyet = 0 AND (@ConLai = 0 OR @GhiChu IS NULL))
        THROW 56004, N'Cần ghi rõ yêu cầu và còn lượt sửa.', 1;

    DECLARE @Moi varchar(24) = CASE WHEN @Duyet = 1 THEN 'dang_hoan_thien' ELSE 'dang_phac_thao' END;
    DECLARE @BayGio datetime2(7) = SYSUTCDATETIME();
    UPDATE dbo.DON_COMMISSION SET TrangThai = @Moi, SoLuotSuaCon = SoLuotSuaCon - (1 - CONVERT(int, @Duyet)),
        PhienBan = PhienBan + 1, NgayCapNhat = @BayGio WHERE Id = @DonId;
    INSERT dbo.LICH_SU_TRANG_THAI (DonId, TrangThaiCu, TrangThaiMoi, NguoiDoiId, GhiChu, ThoiDiem)
    VALUES (@DonId, @Cu, @Moi, @TaiKhoanId, @GhiChu, @BayGio);
    COMMIT TRANSACTION;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_BanGiao_DanhSach
    @TaiKhoanId int, @Ma varchar(8), @QuanTri bit
AS
BEGIN
    SET NOCOUNT ON;
    IF @QuanTri = 1 EXEC dbo.sp_QT_Don_Quyen @TaiKhoanId;

    DECLARE @DonId int, @TrangThai varchar(24), @DuTien bit;
    SELECT @DonId = d.Id, @TrangThai = d.TrangThai,
        @DuTien = CASE WHEN d.TongTien = COALESCE(p.DaTra, 0) THEN 1 ELSE 0 END
    FROM dbo.DON_COMMISSION AS d
    CROSS APPLY (SELECT SUM(SoTien) AS DaTra FROM dbo.THANH_TOAN WHERE DonId = d.Id) AS p
    WHERE d.Ma = @Ma AND d.LuuTru = 0 AND (@QuanTri = 1 OR (d.TaiKhoanId = @TaiKhoanId
        AND EXISTS (SELECT 1 FROM dbo.TAI_KHOAN WHERE Id = @TaiKhoanId AND HoatDong = 1 AND DaXoa = 0)));

    SELECT @DonId AS DonId, @TrangThai AS TrangThai, @DuTien AS DuTien;
    SELECT Id, TenGoc, KichThuoc, NgayTao FROM dbo.FILE_BAN_GIAO
    WHERE DonId = @DonId AND DaGo = 0 AND (@QuanTri = 1
        OR (@DuTien = 1 AND @TrangThai IN ('cho_thanh_toan', 'da_giao')))
    ORDER BY Id;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_BanGiao_LayTep
    @TaiKhoanId int, @Id int
AS
BEGIN
    SET NOCOUNT ON;
    SELECT f.TenTep, f.TenGoc, f.LoaiNoiDung
    FROM dbo.FILE_BAN_GIAO AS f
    INNER JOIN dbo.DON_COMMISSION AS d ON d.Id = f.DonId
    INNER JOIN dbo.TAI_KHOAN AS a ON a.Id = @TaiKhoanId AND a.HoatDong = 1 AND a.DaXoa = 0
    CROSS APPLY (SELECT SUM(SoTien) AS DaTra FROM dbo.THANH_TOAN WHERE DonId = d.Id) AS p
    WHERE f.Id = @Id AND f.DaGo = 0 AND d.LuuTru = 0 AND d.TaiKhoanId = a.Id
        AND d.TrangThai IN ('cho_thanh_toan', 'da_giao') AND d.TongTien = COALESCE(p.DaTra, 0);
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_QT_BanGiao_Ghi
    @NguoiThucHienId int, @Ma varchar(8), @Id int = NULL, @TenTep uniqueidentifier = NULL,
    @TenGoc nvarchar(140) = NULL, @Loai varchar(10) = NULL, @KichThuoc int = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRANSACTION;
    EXEC dbo.sp_QT_Don_Quyen @NguoiThucHienId;
    DECLARE @DonId int, @TrangThai varchar(24);
    SELECT @DonId = Id, @TrangThai = TrangThai FROM dbo.DON_COMMISSION WITH (UPDLOCK, HOLDLOCK)
    WHERE Ma = @Ma AND LuuTru = 0;
    IF @DonId IS NULL THROW 56002, N'Không tìm thấy đơn.', 1;
    IF @TrangThai NOT IN ('dang_hoan_thien', 'cho_thanh_toan', 'da_giao')
        THROW 56004, N'Đơn chưa đến bước bàn giao.', 1;

    IF @Id IS NOT NULL
    BEGIN
        SELECT @TenTep = TenTep, @Loai = LoaiNoiDung FROM dbo.FILE_BAN_GIAO WHERE Id = @Id AND DonId = @DonId AND DaGo = 0;
        IF @@ROWCOUNT = 0 THROW 56002, N'Không tìm thấy file bàn giao của đơn.', 1;
        UPDATE dbo.FILE_BAN_GIAO SET DaGo = 1 WHERE Id = @Id;
    END
    ELSE
    BEGIN
        IF @TenTep IS NULL OR NULLIF(LTRIM(RTRIM(@TenGoc)), N'') IS NULL
            OR ISNULL(@Loai, '') NOT IN ('image/png', 'image/jpeg') OR ISNULL(@KichThuoc, 0) NOT BETWEEN 1 AND 5242880
            THROW 56004, N'File bàn giao không hợp lệ.', 1;
        IF (SELECT COUNT(*) FROM dbo.FILE_BAN_GIAO WHERE DonId = @DonId AND DaGo = 0) >= 6
            THROW 56004, N'Mỗi đơn có tối đa 6 file bàn giao.', 1;
        INSERT dbo.FILE_BAN_GIAO (DonId, TenTep, TenGoc, LoaiNoiDung, KichThuoc, NguoiTaiId)
        VALUES (@DonId, @TenTep, @TenGoc, @Loai, @KichThuoc, @NguoiThucHienId);
    END;
    COMMIT TRANSACTION;
    SELECT @TenTep AS TenTep, @Loai AS LoaiNoiDung;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_QT_DieuKhoan_Lay
    @AdminId int, @Id int = NULL
AS
BEGIN
    SET NOCOUNT ON;
    EXEC dbo.sp_QT_Don_Quyen @AdminId, @ChiAdmin = 1;
    SELECT Id, PhienBan, TieuDe, NgayHieuLuc, TrangThai, LanSua
    FROM dbo.DIEU_KHOAN WHERE @Id IS NULL OR Id = @Id
    ORDER BY CASE TrangThai WHEN 'ap_dung' THEN 0 WHEN 'nhap' THEN 1 ELSE 2 END, Id DESC;
    IF @Id IS NOT NULL
        SELECT ThuTu, TieuDe, NoiDung FROM dbo.DIEU_KHOAN_MUC WHERE DieuKhoanId = @Id ORDER BY ThuTu;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_QT_DieuKhoan_Ghi
    @AdminId int, @ThaoTac varchar(5), @Id int = NULL, @LanSua int = NULL,
    @PhienBan nvarchar(20) = NULL, @TieuDe nvarchar(120) = NULL, @Muc dbo.MucDieuKhoan READONLY
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRANSACTION;
    EXEC dbo.sp_QT_Don_Quyen @AdminId, @ChiAdmin = 1;
    IF @ThaoTac IS NULL OR @ThaoTac NOT IN ('luu', 'ap', 'xoa')
        THROW 56004, N'Thao tác không hợp lệ.', 1;

    DECLARE @Khoa int;
    EXEC @Khoa = sys.sp_getapplock @Resource = N'NaSmith:DieuKhoan', @LockMode = 'Exclusive',
        @LockOwner = 'Transaction', @LockTimeout = 5000;
    IF @Khoa < 0 THROW 56003, N'Có người khác đang cập nhật điều khoản.', 1;

    DECLARE @TrangThai varchar(10), @LanHienTai int, @HomNay date = CONVERT(date, DATEADD(hour, 7, SYSUTCDATETIME()));
    IF @Id IS NOT NULL
    BEGIN
        SELECT @TrangThai = TrangThai, @LanHienTai = LanSua FROM dbo.DIEU_KHOAN WITH (UPDLOCK, HOLDLOCK) WHERE Id = @Id;
        IF @TrangThai IS NULL THROW 56002, N'Không tìm thấy điều khoản.', 1;
        IF @TrangThai <> 'nhap' OR @LanSua IS NULL OR @LanHienTai <> @LanSua
            THROW 56003, N'Bản nháp vừa thay đổi hoặc đã được công bố.', 1;
    END
    ELSE IF @ThaoTac <> 'luu' THROW 56004, N'Cần chọn bản nháp.', 1;

    IF @ThaoTac = 'xoa'
    BEGIN
        IF EXISTS (SELECT 1 FROM dbo.DON_COMMISSION WHERE DieuKhoanId = @Id)
            THROW 56004, N'Điều khoản đã được tham chiếu bởi một đơn.', 1;
        DELETE dbo.DIEU_KHOAN_MUC WHERE DieuKhoanId = @Id;
        DELETE dbo.DIEU_KHOAN WHERE Id = @Id;
    END
    ELSE IF @ThaoTac = 'ap'
    BEGIN
        IF NOT EXISTS (SELECT 1 FROM dbo.DIEU_KHOAN_MUC WHERE DieuKhoanId = @Id)
            THROW 56004, N'Cần ít nhất một mục điều khoản trước khi áp dụng.', 1;
        UPDATE dbo.DIEU_KHOAN SET TrangThai = 'luu_tru', LanSua = LanSua + 1 WHERE TrangThai = 'ap_dung';
        UPDATE dbo.DIEU_KHOAN SET TrangThai = 'ap_dung', NgayHieuLuc = @HomNay, LanSua = LanSua + 1 WHERE Id = @Id;
    END
    ELSE
    BEGIN
        SET @PhienBan = LTRIM(RTRIM(@PhienBan));
        SET @TieuDe = LTRIM(RTRIM(@TieuDe));
        IF NULLIF(@PhienBan, N'') IS NULL OR NULLIF(@TieuDe, N'') IS NULL
            OR (SELECT COUNT(*) FROM @Muc) NOT BETWEEN 1 AND 12
            OR EXISTS (SELECT 1 FROM @Muc WHERE ThuTu NOT BETWEEN 1 AND 12
                OR LEN(LTRIM(RTRIM(TieuDe))) = 0 OR LEN(LTRIM(RTRIM(NoiDung))) = 0)
            THROW 56004, N'Tiêu đề và các mục điều khoản là bắt buộc.', 1;
        IF EXISTS (SELECT 1 FROM dbo.DIEU_KHOAN WHERE PhienBan = @PhienBan AND (@Id IS NULL OR Id <> @Id))
            THROW 56007, N'Mã phiên bản điều khoản đã được sử dụng.', 1;
        IF @Id IS NULL
        BEGIN
            INSERT dbo.DIEU_KHOAN (PhienBan, TieuDe, NgayHieuLuc, TrangThai) VALUES (@PhienBan, @TieuDe, @HomNay, 'nhap');
            SET @Id = SCOPE_IDENTITY();
        END
        ELSE
        BEGIN
            UPDATE dbo.DIEU_KHOAN SET PhienBan = @PhienBan, TieuDe = @TieuDe, LanSua = LanSua + 1 WHERE Id = @Id;
            DELETE dbo.DIEU_KHOAN_MUC WHERE DieuKhoanId = @Id;
        END;
        INSERT dbo.DIEU_KHOAN_MUC (DieuKhoanId, ThuTu, TieuDe, NoiDung) SELECT @Id, ThuTu, TieuDe, NoiDung FROM @Muc;
    END;
    COMMIT TRANSACTION;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_LienHe_Gui
    @MaGui uniqueidentifier, @HoTen nvarchar(100), @Email nvarchar(254), @TieuDe nvarchar(120), @NoiDung nvarchar(2000)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    IF @MaGui IS NULL OR ISNULL(LEN(LTRIM(RTRIM(@HoTen))), 0) = 0
        OR ISNULL(LEN(LTRIM(RTRIM(@Email))), 0) = 0 OR ISNULL(LEN(LTRIM(RTRIM(@TieuDe))), 0) = 0
        OR ISNULL(LEN(LTRIM(RTRIM(@NoiDung))), 0) < 10
        THROW 56004, N'Nội dung liên hệ không hợp lệ.', 1;
    BEGIN TRANSACTION;
    IF NOT EXISTS (SELECT 1 FROM dbo.LIEN_HE WITH (UPDLOCK, HOLDLOCK) WHERE MaGui = @MaGui)
        INSERT dbo.LIEN_HE (MaGui, HoTen, Email, TieuDe, NoiDung) VALUES (@MaGui, @HoTen, @Email, @TieuDe, @NoiDung);
    COMMIT TRANSACTION;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_QT_LienHe_Lay
    @AdminId int, @Id int = NULL, @ChuaDoc bit = 0, @Trang int = 1
AS
BEGIN
    SET NOCOUNT ON;
    EXEC dbo.sp_QT_Don_Quyen @AdminId, @ChiAdmin = 1;
    IF @Id IS NOT NULL
    BEGIN
        SELECT Id, HoTen, Email, TieuDe, NoiDung, NgayTao, DocLuc FROM dbo.LIEN_HE WHERE Id = @Id;
        RETURN;
    END;

    SELECT Id, HoTen, Email, TieuDe, NgayTao, DocLuc INTO #Thu
    FROM dbo.LIEN_HE WHERE @ChuaDoc = 0 OR DocLuc IS NULL;
    DECLARE @Tong int = (SELECT COUNT(*) FROM #Thu);
    SET @Trang = CASE WHEN ISNULL(@Trang, 0) < 1 OR @Tong = 0 THEN 1
        WHEN @Trang > (@Tong + 14) / 15 THEN (@Tong + 14) / 15 ELSE @Trang END;
    SELECT Id, HoTen, Email, TieuDe, NgayTao, DocLuc FROM #Thu ORDER BY NgayTao DESC, Id DESC
    OFFSET (@Trang - 1) * 15 ROWS FETCH NEXT 15 ROWS ONLY;
    SELECT @Tong AS Tong, @Trang AS Trang;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_QT_LienHe_DaDoc
    @AdminId int, @Id int
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRANSACTION;
    EXEC dbo.sp_QT_Don_Quyen @AdminId, @ChiAdmin = 1;
    UPDATE dbo.LIEN_HE SET DocLuc = COALESCE(DocLuc, SYSUTCDATETIME()) WHERE Id = @Id;
    IF @@ROWCOUNT = 0 THROW 56002, N'Không tìm thấy tin nhắn.', 1;
    COMMIT TRANSACTION;
END;
GO
