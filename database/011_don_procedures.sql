USE [CommissionNaSmith];
GO

CREATE OR ALTER PROCEDURE dbo.sp_DieuKhoan_Lay
    @Id int = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT Id, PhienBan, TieuDe, NgayHieuLuc
    INTO #Ban
    FROM dbo.DIEU_KHOAN
    WHERE (@Id IS NULL AND TrangThai = 'ap_dung')
        OR (Id = @Id AND TrangThai IN ('ap_dung', 'luu_tru'));

    SELECT Id, PhienBan, TieuDe, NgayHieuLuc FROM #Ban;
    SELECT m.ThuTu, m.TieuDe, m.NoiDung
    FROM dbo.DIEU_KHOAN_MUC AS m INNER JOIN #Ban AS b ON b.Id = m.DieuKhoanId
    ORDER BY m.ThuTu;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_DonCommission_Tao
    @TaiKhoanId int,
    @MaYeuCau uniqueidentifier,
    @TieuDe nvarchar(120),
    @Brief nvarchar(4000),
    @LienHeThem nvarchar(200),
    @HanMongMuon date,
    @DieuKhoanId int,
    @DongY bit,
    @TongDaXem decimal(18,0),
    @Dong dbo.DongDatDon READONLY,
    @TuyChon dbo.TuyChonDatDon READONLY,
    @Anh dbo.AnhDatDon READONLY,
    @DaTao bit = NULL OUTPUT,
    @NguoiTaoHoId int = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRANSACTION;

    IF @NguoiTaoHoId IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM dbo.TAI_KHOAN WITH (HOLDLOCK)
        WHERE Id = @NguoiTaoHoId AND VaiTro IN ('admin', 'staff') AND HoatDong = 1 AND DaXoa = 0)
        THROW 56001, N'Không có quyền tạo đơn hộ khách.', 1;

    -- Chỉ tuần tự hóa các lần gửi cùng mã; các mã khác khóa slot theo thứ tự gói.
    DECLARE @KhoaYeuCau nvarchar(255) = CONCAT(N'DonCommission:', @TaiKhoanId, N':', @MaYeuCau);
    DECLARE @KetQuaKhoa int;
    EXEC @KetQuaKhoa = sys.sp_getapplock @Resource = @KhoaYeuCau,
        @LockMode = 'Exclusive', @LockOwner = 'Transaction';
    IF @KetQuaKhoa < 0
        THROW 52007, N'Chưa lấy được khóa gửi yêu cầu commission.', 1;

    SET @DaTao = 0;
    DECLARE @DonId int;
    SELECT @DonId = Id FROM dbo.DON_COMMISSION
    WHERE TaiKhoanId = @TaiKhoanId AND MaYeuCau = @MaYeuCau;

    IF @DonId IS NULL
    BEGIN
        IF NOT EXISTS (SELECT 1 FROM dbo.TAI_KHOAN WITH (HOLDLOCK)
            WHERE Id = @TaiKhoanId AND VaiTro = 'khach' AND HoatDong = 1 AND DaXoa = 0)
            THROW 52005, N'Tài khoản không có quyền đặt commission.', 1;

        IF ISNULL(@DongY, 0) <> 1 OR NOT EXISTS (
            SELECT 1 FROM dbo.DIEU_KHOAN WITH (HOLDLOCK) WHERE Id = @DieuKhoanId AND TrangThai = 'ap_dung')
            THROW 52003, N'Cần đồng ý phiên bản điều khoản đang áp dụng.', 1;

        IF (SELECT COUNT(*) FROM @Dong) NOT BETWEEN 1 AND 6
            OR EXISTS (SELECT 1 FROM @Dong WHERE STT NOT BETWEEN 1 AND 6)
            OR (SELECT COUNT(*) FROM @Anh) > 5
            OR EXISTS (SELECT 1 FROM @Anh WHERE ThuTu NOT BETWEEN 1 AND 5
                OR LoaiNoiDung NOT IN ('image/jpeg', 'image/png') OR KichThuoc NOT BETWEEN 1 AND 5242880)
            THROW 52004, N'Danh sách tác phẩm hoặc ảnh tham chiếu không hợp lệ.', 1;

        DECLARE @Goi table (
            Id int PRIMARY KEY, SoLuong int NOT NULL, TenGoi nvarchar(120) NULL,
            TenDanhMuc nvarchar(100) NULL, Gia decimal(18,0) NULL);
        INSERT @Goi (Id, SoLuong) SELECT GoiId, COUNT(*) FROM @Dong GROUP BY GoiId;

        -- Lấy khóa từng gói theo cùng thứ tự, kể cả khi một đơn có nhiều gói.
        DECLARE @GoiId int = (SELECT MIN(Id) FROM @Goi);
        WHILE @GoiId IS NOT NULL
        BEGIN
            UPDATE ds SET TenGoi = g.Ten, TenDanhMuc = m.Ten, Gia = g.Gia
            FROM @Goi AS ds
            INNER JOIN dbo.GOI_COMMISSION AS g WITH (UPDLOCK, HOLDLOCK) ON g.Id = ds.Id
            INNER JOIN dbo.DANH_MUC AS m WITH (HOLDLOCK) ON m.Id = g.DanhMucId
            WHERE ds.Id = @GoiId AND g.HoatDong = 1 AND g.DaXoa = 0 AND m.HoatDong = 1 AND m.DaXoa = 0
                AND ds.SoLuong <= g.SoSlot - g.SoSlotDangDung;

            IF @@ROWCOUNT = 0
                THROW 52001, N'Gói không còn công khai hoặc không đủ slot.', 1;

            SELECT @GoiId = MIN(Id) FROM @Goi WHERE Id > @GoiId;
        END;

        DECLARE @LuaChon table (
            STT int, TuyChonId int, TenTuyChon nvarchar(120), GiaThem decimal(18,0), SoLuong int,
            PRIMARY KEY (STT, TuyChonId));
        INSERT @LuaChon (STT, TuyChonId, TenTuyChon, GiaThem, SoLuong)
        SELECT l.STT, l.TuyChonId, t.Ten, t.GiaThem, l.SoLuong
        FROM @TuyChon AS l
        INNER JOIN @Dong AS d ON d.STT = l.STT
        INNER JOIN dbo.TUY_CHON AS t WITH (HOLDLOCK) ON t.Id = l.TuyChonId AND t.GoiId = d.GoiId
        WHERE t.HoatDong = 1 AND t.DaXoa = 0 AND l.SoLuong BETWEEN 1 AND t.SoLuongToiDa;

        IF @@ROWCOUNT <> (SELECT COUNT(*) FROM @TuyChon)
            THROW 52004, N'Tùy chọn hoặc số lượng không hợp lệ.', 1;

        DECLARE @DongGia table (STT int PRIMARY KEY, GoiId int, ThanhTien decimal(18,0));
        INSERT @DongGia
        SELECT d.STT, d.GoiId, g.Gia + COALESCE(SUM(l.GiaThem * l.SoLuong), 0)
        FROM @Dong AS d INNER JOIN @Goi AS g ON g.Id = d.GoiId
        LEFT JOIN @LuaChon AS l ON l.STT = d.STT
        GROUP BY d.STT, d.GoiId, g.Gia;

        DECLARE @TongTien decimal(18,0) = (SELECT SUM(ThanhTien) FROM @DongGia);
        IF @TongDaXem IS NULL OR @TongTien <> @TongDaXem
            THROW 52002, N'Giá đã thay đổi.', 1;

        DECLARE @BayGio datetime2(7) = SYSUTCDATETIME();
        INSERT dbo.DON_COMMISSION
            (TaiKhoanId, MaYeuCau, TieuDe, Brief, LienHeThem, HanMongMuon, TongTien, TienCoc,
             DieuKhoanId, NgayDongY, NgayTao, NgayCapNhat)
        VALUES (@TaiKhoanId, @MaYeuCau, @TieuDe, @Brief, @LienHeThem, @HanMongMuon, @TongTien,
            CEILING(@TongTien / 2.0), @DieuKhoanId, @BayGio, @BayGio, @BayGio);
        SET @DonId = SCOPE_IDENTITY();

        INSERT dbo.CHI_TIET_DON (DonId, STT, GoiId, TenGoi, TenDanhMuc, GiaGoi, ThanhTien)
        SELECT @DonId, d.STT, d.GoiId, g.TenGoi, g.TenDanhMuc, g.Gia, d.ThanhTien
        FROM @DongGia AS d INNER JOIN @Goi AS g ON d.GoiId = g.Id;

        INSERT dbo.CHI_TIET_TUY_CHON (ChiTietId, TuyChonId, TenTuyChon, GiaThem, SoLuong)
        SELECT c.Id, l.TuyChonId, l.TenTuyChon, l.GiaThem, l.SoLuong
        FROM @LuaChon AS l INNER JOIN dbo.CHI_TIET_DON AS c ON c.DonId = @DonId AND c.STT = l.STT;

        INSERT dbo.ANH_THAM_CHIEU (DonId, TenTep, TenGoc, LoaiNoiDung, KichThuoc, ThuTu)
        SELECT @DonId, TenTep, TenGoc, LoaiNoiDung, KichThuoc, ThuTu FROM @Anh;

        INSERT dbo.LICH_SU_TRANG_THAI (DonId, TrangThaiMoi, NguoiDoiId, ThoiDiem, GhiChu)
        VALUES (@DonId, 'cho_xac_nhan', COALESCE(@NguoiTaoHoId, @TaiKhoanId), @BayGio,
            CASE WHEN @NguoiTaoHoId IS NOT NULL THEN N'Tạo đơn hộ khách.' END);

        UPDATE g SET SoSlotDangDung = g.SoSlotDangDung + ds.SoLuong
        FROM dbo.GOI_COMMISSION AS g INNER JOIN @Goi AS ds ON ds.Id = g.Id;
        SET @DaTao = 1;
    END;

    COMMIT TRANSACTION;
    SELECT Id, Ma FROM dbo.DON_COMMISSION WHERE Id = @DonId;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_DonCommission_TimYeuCau
    @TaiKhoanId int,
    @MaYeuCau uniqueidentifier
AS
BEGIN
    SET NOCOUNT ON;
    SELECT Id, Ma FROM dbo.DON_COMMISSION WHERE TaiKhoanId = @TaiKhoanId AND MaYeuCau = @MaYeuCau;
    SELECT a.TenTep FROM dbo.ANH_THAM_CHIEU AS a INNER JOIN dbo.DON_COMMISSION AS d ON d.Id = a.DonId
    WHERE d.TaiKhoanId = @TaiKhoanId AND d.MaYeuCau = @MaYeuCau;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_DonCommission_DanhSachCuaToi
    @TaiKhoanId int,
    @Trang int,
    @KichThuoc int
AS
BEGIN
    SET NOCOUNT ON;
    SET @KichThuoc = CASE WHEN @KichThuoc BETWEEN 1 AND 100 THEN @KichThuoc ELSE 10 END;
    SET @Trang = CASE WHEN @Trang > 0 THEN @Trang ELSE 1 END;

    SELECT d.Id, d.Ma, d.NgayTao, d.TrangThai, d.TongTien,
        (SELECT COUNT(*) FROM dbo.CHI_TIET_DON AS c WHERE c.DonId = d.Id) AS SoTacPham,
        CONVERT(bit, CASE WHEN EXISTS (SELECT 1 FROM dbo.TIEN_DO AS t
            WHERE t.DonId = d.Id AND t.HienThi = 1
                AND (d.KhachXemLuc IS NULL OR COALESCE(t.NgaySua, t.ThoiDiem) > d.KhachXemLuc))
            THEN 1 ELSE 0 END) AS CoCapNhatMoi
    FROM dbo.DON_COMMISSION AS d WHERE d.TaiKhoanId = @TaiKhoanId AND d.LuuTru = 0
    ORDER BY d.NgayTao DESC, d.Id DESC
    OFFSET (CONVERT(bigint, @Trang) - 1) * @KichThuoc ROWS FETCH NEXT @KichThuoc ROWS ONLY;

    SELECT COUNT(*) AS TongSoDon FROM dbo.DON_COMMISSION WHERE TaiKhoanId = @TaiKhoanId AND LuuTru = 0;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_DonCommission_ChiTietCuaToi
    @TaiKhoanId int,
    @Ma varchar(8)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRANSACTION;

    DECLARE @DonId int;
    SELECT @DonId = Id FROM dbo.DON_COMMISSION WITH (UPDLOCK, HOLDLOCK)
    WHERE Ma = @Ma AND TaiKhoanId = @TaiKhoanId AND LuuTru = 0;

    IF @DonId IS NOT NULL
    BEGIN
        DECLARE @XemLuc datetime2(7) = SYSUTCDATETIME();
        UPDATE dbo.DON_COMMISSION SET KhachXemLuc = @XemLuc WHERE Id = @DonId;

        SELECT d.*, k.PhienBan AS PhienBanDieuKhoan,
            COALESCE(p.DaTra, 0) AS DaThanhToan,
            CONVERT(bit, CASE WHEN p.SoKhoan = 0 AND d.TrangThai IN ('cho_xac_nhan', 'cho_dat_coc')
                THEN 1 ELSE 0 END) AS CoTheHuy
        FROM dbo.DON_COMMISSION AS d INNER JOIN dbo.DIEU_KHOAN AS k ON k.Id = d.DieuKhoanId
        CROSS APPLY (SELECT SUM(SoTien) AS DaTra, COUNT(*) AS SoKhoan FROM dbo.THANH_TOAN WHERE DonId = d.Id) AS p
        WHERE d.Id = @DonId;

        SELECT Id, STT, TenGoi, TenDanhMuc, GiaGoi, ThanhTien FROM dbo.CHI_TIET_DON WHERE DonId = @DonId ORDER BY STT;
        SELECT t.ChiTietId, t.TenTuyChon, t.GiaThem, t.SoLuong
        FROM dbo.CHI_TIET_TUY_CHON AS t INNER JOIN dbo.CHI_TIET_DON AS c ON c.Id = t.ChiTietId
        WHERE c.DonId = @DonId ORDER BY c.STT, t.TuyChonId;
        SELECT Id, TenGoc FROM dbo.ANH_THAM_CHIEU WHERE DonId = @DonId ORDER BY ThuTu;
        SELECT TrangThaiCu, TrangThaiMoi, ThoiDiem, GhiChu,
            CONVERT(bit, CASE WHEN NguoiDoiId = @TaiKhoanId THEN 1 ELSE 0 END) AS CuaKhach
        FROM dbo.LICH_SU_TRANG_THAI
        WHERE DonId = @DonId ORDER BY ThoiDiem, Id;
        SELECT Id, TieuDe, GhiChu, CONVERT(bit, CASE WHEN TenTepAnh IS NULL THEN 0 ELSE 1 END) AS CoAnh, ThoiDiem
        FROM dbo.TIEN_DO WHERE DonId = @DonId AND HienThi = 1 AND ThoiDiem <= @XemLuc ORDER BY ThoiDiem DESC, Id DESC;
    END;

    COMMIT TRANSACTION;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_DonCommission_TraSlot
    @DonId int
AS
BEGIN
    SET NOCOUNT ON;

    -- Gọi sau khi khóa đơn trong giao dịch chuyển trạng thái.
    DECLARE @Goi table (Id int PRIMARY KEY, SoLuong int NOT NULL);
    INSERT @Goi SELECT GoiId, COUNT(*) FROM dbo.CHI_TIET_DON WHERE DonId = @DonId GROUP BY GoiId;

    DECLARE @GoiId int = (SELECT MIN(Id) FROM @Goi);
    WHILE @GoiId IS NOT NULL
    BEGIN
        UPDATE g SET SoSlotDangDung = g.SoSlotDangDung - ds.SoLuong
        FROM dbo.GOI_COMMISSION AS g WITH (UPDLOCK, HOLDLOCK) INNER JOIN @Goi AS ds ON ds.Id = g.Id
        WHERE g.Id = @GoiId;

        SELECT @GoiId = MIN(Id) FROM @Goi WHERE Id > @GoiId;
    END;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_DonCommission_KhachHuy
    @TaiKhoanId int,
    @Ma varchar(8),
    @PhienBan int
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRANSACTION;

    DECLARE @DonId int, @TrangThai varchar(24), @PhienBanHienTai int;
    SELECT @DonId = Id, @TrangThai = TrangThai, @PhienBanHienTai = PhienBan
    FROM dbo.DON_COMMISSION WITH (UPDLOCK, HOLDLOCK)
    WHERE Ma = @Ma AND TaiKhoanId = @TaiKhoanId AND LuuTru = 0;

    IF @DonId IS NULL
        THROW 52005, N'Không tìm thấy đơn của tài khoản.', 1;

    IF @PhienBan IS NULL OR @PhienBan <> @PhienBanHienTai OR @TrangThai NOT IN ('cho_xac_nhan', 'cho_dat_coc')
        OR EXISTS (SELECT 1 FROM dbo.THANH_TOAN WITH (UPDLOCK, HOLDLOCK) WHERE DonId = @DonId)
        THROW 52006, N'Đơn đã thay đổi hoặc không thể hủy.', 1;

    EXEC dbo.sp_DonCommission_TraSlot @DonId;

    DECLARE @BayGio datetime2(7) = SYSUTCDATETIME();
    UPDATE dbo.DON_COMMISSION SET TrangThai = 'da_huy', PhienBan = PhienBan + 1, NgayCapNhat = @BayGio
    WHERE Id = @DonId;

    INSERT dbo.LICH_SU_TRANG_THAI (DonId, TrangThaiCu, TrangThaiMoi, NguoiDoiId, ThoiDiem)
    VALUES (@DonId, @TrangThai, 'da_huy', @TaiKhoanId, @BayGio);

    COMMIT TRANSACTION;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_AnhThamChieu_Lay
    @Id int,
    @TaiKhoanId int,
    @LaQuanTri bit,
    @LaTienDo bit = 0
AS
BEGIN
    SET NOCOUNT ON;

    SELECT @LaQuanTri = CASE WHEN @LaQuanTri = 1 AND VaiTro IN ('admin', 'staff') THEN 1 ELSE 0 END
    FROM dbo.TAI_KHOAN WHERE Id = @TaiKhoanId AND HoatDong = 1 AND DaXoa = 0;
    IF @@ROWCOUNT = 0 SET @TaiKhoanId = NULL;
    IF @TaiKhoanId IS NULL SET @LaQuanTri = 0;

    IF @LaTienDo = 1
        SELECT p.TenTepAnh
        FROM dbo.TIEN_DO AS p INNER JOIN dbo.DON_COMMISSION AS d ON d.Id = p.DonId
        WHERE p.Id = @Id AND p.TenTepAnh IS NOT NULL
            AND (@LaQuanTri = 1 OR (d.TaiKhoanId = @TaiKhoanId AND d.LuuTru = 0 AND p.HienThi = 1));
    ELSE
        SELECT a.TenTep, a.LoaiNoiDung
        FROM dbo.ANH_THAM_CHIEU AS a INNER JOIN dbo.DON_COMMISSION AS d ON d.Id = a.DonId
        WHERE a.Id = @Id AND (@LaQuanTri = 1 OR (d.TaiKhoanId = @TaiKhoanId AND d.LuuTru = 0));
END;
GO
