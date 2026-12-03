USE [CommissionNaSmith];
GO

CREATE OR ALTER PROCEDURE dbo.sp_QT_Don_Quyen
    @NguoiThucHienId int,
    @ChiAdmin bit = 0
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM dbo.TAI_KHOAN WITH (HOLDLOCK)
        WHERE Id = @NguoiThucHienId AND HoatDong = 1 AND DaXoa = 0
            AND (VaiTro = 'admin' OR (@ChiAdmin = 0 AND VaiTro = 'staff')))
        THROW 56001, N'Không có quyền thực hiện thao tác trên đơn commission.', 1;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_QT_Don_DanhSach
    @NguoiThucHienId int,
    @Tim nvarchar(120),
    @TrangThai varchar(24),
    @LuuTru bit,
    @Trang int
AS
BEGIN
    SET NOCOUNT ON;
    EXEC dbo.sp_QT_Don_Quyen @NguoiThucHienId;

    DECLARE @Mau nvarchar(242);
    SET @Mau = N'%' + REPLACE(REPLACE(REPLACE(REPLACE(@Tim, N'~', N'~~'),
        N'%', N'~%'), N'_', N'~_'), N'[', N'~[') + N'%';

    SELECT d.Id, d.Ma, d.TieuDe, d.TrangThai, d.TongTien, d.NgayTao, t.HoTen, t.Email
    INTO #KetQua
    FROM dbo.DON_COMMISSION AS d
    INNER JOIN dbo.TAI_KHOAN AS t ON t.Id = d.TaiKhoanId
    WHERE d.LuuTru = @LuuTru AND (@TrangThai IS NULL OR d.TrangThai = @TrangThai)
        AND (@Tim IS NULL OR d.Ma LIKE @Mau ESCAPE N'~' OR d.TieuDe LIKE @Mau ESCAPE N'~'
            OR t.HoTen LIKE @Mau ESCAPE N'~' OR t.Email LIKE @Mau ESCAPE N'~'
            OR t.DienThoai LIKE @Mau ESCAPE N'~');

    DECLARE @Tong int = (SELECT COUNT(*) FROM #KetQua);
    SET @Trang = CASE WHEN ISNULL(@Trang, 0) < 1 THEN 1 WHEN @Trang > (@Tong + 9) / 10 AND @Tong > 0
        THEN (@Tong + 9) / 10 WHEN @Tong = 0 THEN 1 ELSE @Trang END;

    SELECT Ma, TieuDe, TrangThai, TongTien, NgayTao, HoTen, Email FROM #KetQua
    ORDER BY NgayTao DESC, Id DESC
    OFFSET (@Trang - 1) * 10 ROWS FETCH NEXT 10 ROWS ONLY;
    SELECT @Tong AS Tong, @Trang AS Trang;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_QT_Don_DuLieuTao
    @NguoiThucHienId int
AS
BEGIN
    SET NOCOUNT ON;
    EXEC dbo.sp_QT_Don_Quyen @NguoiThucHienId;

    SELECT g.Id, CONCAT(m.Ten, N' · ', g.Ten) AS Ten
    FROM dbo.GOI_COMMISSION AS g INNER JOIN dbo.DANH_MUC AS m ON m.Id = g.DanhMucId
    WHERE g.DaXoa = 0 AND g.HoatDong = 1 AND m.DaXoa = 0 AND m.HoatDong = 1
        AND g.SoSlot > g.SoSlotDangDung
    ORDER BY m.Ten, g.Ten, g.Id;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_QT_Don_TimKhach
    @NguoiThucHienId int,
    @DinhDanh nvarchar(256)
AS
BEGIN
    SET NOCOUNT ON;
    EXEC dbo.sp_QT_Don_Quyen @NguoiThucHienId;

    SELECT Id, HoTen, Email, DienThoai FROM dbo.TAI_KHOAN
    WHERE VaiTro = 'khach' AND HoatDong = 1 AND DaXoa = 0
        AND (Email = @DinhDanh OR DienThoai = @DinhDanh);
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_QT_Don_ChiTiet
    @NguoiThucHienId int,
    @Ma varchar(8)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRANSACTION;
    EXEC dbo.sp_QT_Don_Quyen @NguoiThucHienId;

    DECLARE @DonId int = (SELECT Id FROM dbo.DON_COMMISSION WITH (HOLDLOCK) WHERE Ma = @Ma);

    SELECT d.*, t.HoTen, t.Email, t.DienThoai, k.PhienBan AS PhienBanDieuKhoan,
        COALESCE(p.DaTra, 0) AS DaThanhToan, p.SoKhoan,
        a.HoTen AS NguoiLuuTru
    FROM dbo.DON_COMMISSION AS d
    INNER JOIN dbo.TAI_KHOAN AS t ON t.Id = d.TaiKhoanId
    INNER JOIN dbo.DIEU_KHOAN AS k ON k.Id = d.DieuKhoanId
    LEFT JOIN dbo.TAI_KHOAN AS a ON a.Id = d.NguoiLuuTruId
    CROSS APPLY (SELECT SUM(SoTien) AS DaTra, COUNT(*) AS SoKhoan FROM dbo.THANH_TOAN WHERE DonId = d.Id) AS p
    WHERE d.Id = @DonId;

    SELECT Id, TenGoi, TenDanhMuc, GiaGoi, ThanhTien FROM dbo.CHI_TIET_DON WHERE DonId = @DonId ORDER BY STT;
    SELECT l.ChiTietId, l.TenTuyChon, l.GiaThem, l.SoLuong
    FROM dbo.CHI_TIET_TUY_CHON AS l INNER JOIN dbo.CHI_TIET_DON AS c ON c.Id = l.ChiTietId
    WHERE c.DonId = @DonId ORDER BY c.STT, l.TuyChonId;
    SELECT Id, TenGoc FROM dbo.ANH_THAM_CHIEU WHERE DonId = @DonId ORDER BY ThuTu;
    SELECT s.TrangThaiCu, s.TrangThaiMoi, s.GhiChu, s.ThoiDiem, t.HoTen
    FROM dbo.LICH_SU_TRANG_THAI AS s LEFT JOIN dbo.TAI_KHOAN AS t ON t.Id = s.NguoiDoiId
    WHERE s.DonId = @DonId ORDER BY s.ThoiDiem DESC, s.Id DESC;
    SELECT p.Id, p.TieuDe, p.GhiChu, p.HienThi, p.ThoiDiem, p.NgaySua, t.HoTen, s.HoTen AS NguoiSua,
        CONVERT(bit, CASE WHEN p.TenTepAnh IS NULL THEN 0 ELSE 1 END) AS CoAnh
    FROM dbo.TIEN_DO AS p INNER JOIN dbo.TAI_KHOAN AS t ON t.Id = p.NguoiDangId
    LEFT JOIN dbo.TAI_KHOAN AS s ON s.Id = p.NguoiSuaId
    WHERE p.DonId = @DonId ORDER BY p.ThoiDiem DESC, p.Id DESC;
    SELECT p.Loai, p.SoTien, p.MaChuyenKhoan, p.ThoiDiem, t.HoTen
    FROM dbo.THANH_TOAN AS p INNER JOIN dbo.TAI_KHOAN AS t ON t.Id = p.NguoiXacNhanId
    WHERE p.DonId = @DonId ORDER BY p.ThoiDiem DESC, p.Id DESC;
    COMMIT TRANSACTION;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_QT_Don_Khoa
    @Ma varchar(8),
    @PhienBan int,
    @DonId int OUTPUT,
    @TrangThai varchar(24) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @LuuTru bit, @PhienBanHienTai int;
    SELECT @DonId = Id, @TrangThai = TrangThai, @LuuTru = LuuTru, @PhienBanHienTai = PhienBan
    FROM dbo.DON_COMMISSION WITH (UPDLOCK, HOLDLOCK) WHERE Ma = @Ma;

    IF @DonId IS NULL THROW 56002, N'Không tìm thấy đơn commission.', 1;
    IF @PhienBan IS NULL OR @PhienBan <> @PhienBanHienTai OR @LuuTru = 1
        THROW 56003, N'Đơn đã thay đổi hoặc đã được lưu trữ.', 1;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_QT_Don_CapNhat
    @NguoiThucHienId int,
    @Ma varchar(8),
    @PhienBan int,
    @TrangThaiMoi varchar(24) = NULL,
    @GhiChu nvarchar(500) = NULL,
    @LoaiThanhToan varchar(10) = NULL,
    @SoTien decimal(18,0) = NULL,
    @MaChuyenKhoan nvarchar(100) = NULL,
    @LuuTru bit = 0
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRANSACTION;

    DECLARE @ChiAdmin bit = CASE WHEN @LoaiThanhToan IS NULL THEN 0 ELSE 1 END;
    EXEC dbo.sp_QT_Don_Quyen @NguoiThucHienId, @ChiAdmin;
    DECLARE @DonId int, @TrangThai varchar(24);
    EXEC dbo.sp_QT_Don_Khoa @Ma, @PhienBan, @DonId OUTPUT, @TrangThai OUTPUT;

    DECLARE @BayGio datetime2(7) = SYSUTCDATETIME();
    IF @LuuTru = 1
    BEGIN
        IF @TrangThai <> 'da_huy' OR @TrangThaiMoi IS NOT NULL OR @LoaiThanhToan IS NOT NULL
            THROW 56004, N'Chỉ có thể lưu trữ đơn đã hủy.', 1;
        UPDATE dbo.DON_COMMISSION SET LuuTru = 1, LuuTruLuc = @BayGio, NguoiLuuTruId = @NguoiThucHienId,
            PhienBan = PhienBan + 1, NgayCapNhat = @BayGio WHERE Id = @DonId;
        COMMIT TRANSACTION;
        RETURN;
    END;

    DECLARE @TongTien decimal(18,0), @TienCoc decimal(18,0), @DaTra decimal(38,0), @SoKhoan int;
    SELECT @TongTien = TongTien, @TienCoc = TienCoc FROM dbo.DON_COMMISSION WHERE Id = @DonId;
    SELECT @DaTra = COALESCE(SUM(SoTien), 0), @SoKhoan = COUNT(*) FROM dbo.THANH_TOAN WHERE DonId = @DonId;

    IF @LoaiThanhToan IS NOT NULL
    BEGIN
        SET @MaChuyenKhoan = NULLIF(LTRIM(RTRIM(@MaChuyenKhoan)), N'');
        IF @TrangThaiMoi IS NOT NULL OR @SoTien IS NULL OR @SoTien <= 0 OR @MaChuyenKhoan IS NULL
            OR EXISTS (SELECT 1 FROM dbo.THANH_TOAN WHERE DonId = @DonId AND Loai = @LoaiThanhToan)
            OR NOT ((@LoaiThanhToan = 'coc' AND @TrangThai = 'cho_dat_coc'
                AND @SoKhoan = 0 AND @SoTien = @TienCoc)
                OR (@LoaiThanhToan = 'con_lai' AND @TrangThai = 'cho_thanh_toan' AND @SoTien = @TongTien - @DaTra))
            THROW 56005, N'Khoản thanh toán không khớp với số tiền hoặc trạng thái của đơn.', 1;

        INSERT dbo.THANH_TOAN (DonId, Loai, SoTien, MaChuyenKhoan, NguoiXacNhanId, ThoiDiem)
        VALUES (@DonId, @LoaiThanhToan, @SoTien, @MaChuyenKhoan, @NguoiThucHienId, @BayGio);
        IF @LoaiThanhToan = 'coc'
        BEGIN
            SET @TrangThaiMoi = 'dang_phac_thao';
            SET @GhiChu = N'Đã xác nhận tiền cọc.';
        END;
    END
    ELSE IF @TrangThaiMoi IS NULL OR NOT (
           (@TrangThai = 'cho_xac_nhan' AND @TrangThaiMoi IN ('cho_dat_coc', 'tu_choi'))
        OR (@TrangThai IN ('cho_xac_nhan', 'cho_dat_coc') AND @TrangThaiMoi = 'da_huy' AND @SoKhoan = 0)
        OR (@TrangThai = 'cho_dat_coc' AND @TrangThaiMoi = 'dang_phac_thao' AND @TienCoc = 0)
        OR (@TrangThai = 'dang_phac_thao' AND @TrangThaiMoi = 'cho_duyet_phac_thao')
        OR (@TrangThai = 'cho_duyet_phac_thao' AND @TrangThaiMoi = 'dang_hoan_thien')
        OR (@TrangThai = 'dang_hoan_thien' AND @TrangThaiMoi = 'cho_thanh_toan')
        OR (@TrangThai = 'cho_thanh_toan' AND @TrangThaiMoi = 'da_giao' AND @DaTra = @TongTien))
        THROW 56004, N'Không thể chuyển tới trạng thái đã chọn.', 1;

    IF @TrangThaiMoi IN ('da_huy', 'tu_choi', 'da_giao')
        EXEC dbo.sp_DonCommission_TraSlot @DonId;

    IF @TrangThaiMoi IS NOT NULL
        INSERT dbo.LICH_SU_TRANG_THAI (DonId, TrangThaiCu, TrangThaiMoi, NguoiDoiId, GhiChu, ThoiDiem)
        VALUES (@DonId, @TrangThai, @TrangThaiMoi, @NguoiThucHienId, NULLIF(LTRIM(RTRIM(@GhiChu)), N''), @BayGio);

    UPDATE dbo.DON_COMMISSION SET TrangThai = COALESCE(@TrangThaiMoi, @TrangThai),
        PhienBan = PhienBan + 1, NgayCapNhat = @BayGio WHERE Id = @DonId;
    COMMIT TRANSACTION;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_QT_Don_TienDo
    @NguoiThucHienId int,
    @Ma varchar(8),
    @PhienBan int,
    @Id int = NULL,
    @TieuDe nvarchar(120),
    @GhiChu nvarchar(2000),
    @HienThi bit,
    @TenTepAnh varchar(40) = NULL,
    @GoAnh bit = 0
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRANSACTION;

    EXEC dbo.sp_QT_Don_Quyen @NguoiThucHienId;
    DECLARE @DonId int, @TrangThai varchar(24);
    EXEC dbo.sp_QT_Don_Khoa @Ma, @PhienBan, @DonId OUTPUT, @TrangThai OUTPUT;

    IF NULLIF(LTRIM(RTRIM(@TieuDe)), N'') IS NULL OR NULLIF(LTRIM(RTRIM(@GhiChu)), N'') IS NULL
        OR @HienThi IS NULL OR (@GoAnh = 1 AND @TenTepAnh IS NOT NULL)
        THROW 56006, N'Thông tin cập nhật tiến độ không hợp lệ.', 1;

    IF @TenTepAnh IS NOT NULL AND (DATALENGTH(@TenTepAnh) <> 40
        OR TRY_CONVERT(uniqueidentifier, LEFT(@TenTepAnh, 36)) IS NULL OR RIGHT(@TenTepAnh, 4) NOT IN ('.png', '.jpg'))
        THROW 56006, N'Tên tệp ảnh tiến độ không hợp lệ.', 1;

    DECLARE @BayGio datetime2(7) = SYSUTCDATETIME(), @TenTepCu varchar(40);
    IF @Id IS NULL
    BEGIN
        IF @TrangThai IN ('da_huy', 'tu_choi', 'da_giao')
            THROW 56004, N'Đơn đã kết thúc. Không thể đăng cập nhật mới.', 1;
        INSERT dbo.TIEN_DO (DonId, TieuDe, GhiChu, TenTepAnh, NguoiDangId, ThoiDiem, HienThi)
        VALUES (@DonId, @TieuDe, @GhiChu, @TenTepAnh, @NguoiThucHienId, @BayGio, @HienThi);
    END
    ELSE
    BEGIN
        SELECT @TenTepCu = TenTepAnh FROM dbo.TIEN_DO WHERE Id = @Id AND DonId = @DonId;
        IF @@ROWCOUNT = 0 THROW 56002, N'Không tìm thấy cập nhật tiến độ của đơn.', 1;
        UPDATE dbo.TIEN_DO SET TieuDe = @TieuDe, GhiChu = @GhiChu, HienThi = @HienThi,
            TenTepAnh = CASE WHEN @GoAnh = 1 THEN NULL ELSE COALESCE(@TenTepAnh, TenTepAnh) END,
            NgaySua = @BayGio, NguoiSuaId = @NguoiThucHienId
        WHERE Id = @Id AND DonId = @DonId;
        IF @GoAnh = 0 AND @TenTepAnh IS NULL SET @TenTepCu = NULL;
    END;

    UPDATE dbo.DON_COMMISSION SET PhienBan = PhienBan + 1, NgayCapNhat = @BayGio WHERE Id = @DonId;
    COMMIT TRANSACTION;
    SELECT @TenTepCu AS TenTepCu;
END;
GO
