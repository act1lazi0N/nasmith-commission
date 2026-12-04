USE [CommissionNaSmith];
GO

SET NOCOUNT ON;
SET XACT_ABORT ON;
BEGIN TRANSACTION;

DECLARE @KhachId int = (SELECT Id FROM dbo.TAI_KHOAN WHERE Email = N'demo-khach@nasmith.test' AND VaiTro = 'khach' AND HoatDong = 1 AND DaXoa = 0);
DECLARE @AdminId int = (SELECT Id FROM dbo.TAI_KHOAN WHERE Email = N'demo-admin@nasmith.test' AND VaiTro = 'admin' AND HoatDong = 1 AND DaXoa = 0);
DECLARE @DieuKhoanId int = (SELECT Id FROM dbo.DIEU_KHOAN WHERE PhienBan = N'1.0' AND TrangThai IN ('ap_dung', 'luu_tru'));
IF @KhachId IS NULL OR @AdminId IS NULL OR @DieuKhoanId IS NULL
    THROW 52005, N'Cần tài khoản demo-khach, demo-admin và điều khoản 1.0 đã công bố để tạo đơn demo.', 1;

DECLARE @Buoc table (STT int PRIMARY KEY, TrangThai varchar(24));
INSERT @Buoc VALUES
    (0, 'cho_xac_nhan'), (1, 'cho_dat_coc'), (2, 'dang_phac_thao'), (3, 'cho_duyet_phac_thao'),
    (4, 'dang_hoan_thien'), (5, 'cho_thanh_toan'), (6, 'da_giao'), (7, 'tu_choi'), (8, 'da_huy');

DECLARE @Mau table (STT int PRIMARY KEY, MaYeuCau uniqueidentifier, TieuDe nvarchar(120), GoiUuTien varchar(60));
INSERT @Mau VALUES
    (0, 'f0400000-0000-4000-8000-000000000001', N'Chân dung dưới ánh chiều', 'chan-dung-classic'),
    (1, 'f0400000-0000-4000-8000-000000000002', N'Người giữ ngọn lửa', 'chan-dung-sac-lua'),
    (2, 'f0400000-0000-4000-8000-000000000003', N'Cô gái giữa mùa hoa', 'ban-than-hoa-no'),
    (3, 'f0400000-0000-4000-8000-000000000004', N'Trạm đèn cuối phố', 'ban-than-anh-den'),
    (4, 'f0400000-0000-4000-8000-000000000005', N'Người bạn nhỏ của rừng', 'chibi-meo-nho'),
    (5, 'f0400000-0000-4000-8000-000000000006', N'Rồng đỏ và chiếc chuông', 'chibi-rong-do'),
    (6, 'f0400000-0000-4000-8000-000000000007', N'Phong cảnh bên hồ', 'minh-hoa-ho-mong'),
    (7, 'f0400000-0000-4000-8000-000000000008', N'Bìa truyện đêm mưa', 'minh-hoa-pho-mua'),
    (8, 'f0400000-0000-4000-8000-000000000009', N'Nhân vật của chuyến đi', 'toan-than-lu-hanh');

DECLARE @STT int = 0, @BayGio datetime2(7) = SYSUTCDATETIME();
WHILE @STT <= 8
BEGIN
    DECLARE @MaYeuCau uniqueidentifier, @TieuDe nvarchar(120), @GoiUuTien varchar(60);
    SELECT @MaYeuCau = MaYeuCau, @TieuDe = TieuDe, @GoiUuTien = GoiUuTien FROM @Mau WHERE STT = @STT;

    IF NOT EXISTS (SELECT 1 FROM dbo.DON_COMMISSION WITH (UPDLOCK, HOLDLOCK)
        WHERE TaiKhoanId = @KhachId AND MaYeuCau = @MaYeuCau)
    BEGIN
        DECLARE @GoiId int = NULL, @TenGoi nvarchar(120), @TenDanhMuc nvarchar(100), @Gia decimal(18,0);
        SELECT TOP (1) @GoiId = g.Id, @TenGoi = g.Ten, @TenDanhMuc = m.Ten, @Gia = g.Gia
        FROM dbo.GOI_COMMISSION AS g WITH (UPDLOCK, HOLDLOCK)
        INNER JOIN dbo.DANH_MUC AS m ON m.Id = g.DanhMucId
        WHERE g.HoatDong = 1 AND g.DaXoa = 0 AND m.HoatDong = 1 AND m.DaXoa = 0
            AND (@STT >= 6 OR g.SoSlotDangDung < g.SoSlot)
        ORDER BY CASE WHEN g.Ma = @GoiUuTien THEN 0 ELSE 1 END, g.Id;

        IF @GoiId IS NULL
            THROW 52001, N'Không còn gói công khai có đủ slot để tạo đơn demo.', 1;

        DECLARE @TrangThai varchar(24) = (SELECT TrangThai FROM @Buoc WHERE STT = @STT);
        DECLARE @NgayTao datetime2(7) = DATEADD(day, -2 - 3 * @STT, @BayGio);
        DECLARE @BuocCuoi int = CASE @STT WHEN 7 THEN 0 WHEN 8 THEN 1 ELSE @STT END;
        DECLARE @NgayCapNhat datetime2(7) = DATEADD(day, @BuocCuoi + CASE WHEN @STT > 6 THEN 1 ELSE 0 END, @NgayTao);
        DECLARE @TienCoc decimal(18,0) = CEILING(@Gia / 2.0);

        INSERT dbo.DON_COMMISSION (TaiKhoanId, MaYeuCau, TrangThai, TieuDe, Brief, TongTien, TienCoc,
            DieuKhoanId, NgayDongY, NgayTao, NgayCapNhat, PhienBan)
        VALUES (@KhachId, @MaYeuCau, @TrangThai, @TieuDe,
            N'Minh họa một nhân vật với ánh sáng dịu, tông màu ấm và bố cục thoáng. Nhân vật là trọng tâm của tranh.',
            @Gia, @TienCoc, @DieuKhoanId, @NgayTao, @NgayTao, @NgayCapNhat,
            @BuocCuoi + CASE WHEN @STT > 6 THEN 2 ELSE 1 END);

        DECLARE @DonId int = SCOPE_IDENTITY();
        INSERT dbo.CHI_TIET_DON (DonId, STT, GoiId, TenGoi, TenDanhMuc, GiaGoi, ThanhTien)
        VALUES (@DonId, 1, @GoiId, @TenGoi, @TenDanhMuc, @Gia, @Gia);

        INSERT dbo.LICH_SU_TRANG_THAI (DonId, TrangThaiCu, TrangThaiMoi, NguoiDoiId, ThoiDiem)
        SELECT @DonId, truoc.TrangThai, b.TrangThai, @AdminId, DATEADD(day, b.STT, @NgayTao)
        FROM @Buoc AS b LEFT JOIN @Buoc AS truoc ON truoc.STT = b.STT - 1
        WHERE b.STT <= @BuocCuoi;

        IF @STT IN (7, 8)
            INSERT dbo.LICH_SU_TRANG_THAI (DonId, TrangThaiCu, TrangThaiMoi, NguoiDoiId, ThoiDiem)
            SELECT @DonId, TrangThai, @TrangThai, @AdminId, @NgayCapNhat FROM @Buoc WHERE STT = @BuocCuoi;

        IF @STT BETWEEN 2 AND 6
        BEGIN
            INSERT dbo.THANH_TOAN (DonId, Loai, SoTien, MaChuyenKhoan, NguoiXacNhanId, ThoiDiem)
            VALUES (@DonId, 'coc', @TienCoc, N'DEMO-COC', @AdminId, DATEADD(day, 2, @NgayTao));

            INSERT dbo.TIEN_DO (DonId, TieuDe, GhiChu, NguoiDangId, ThoiDiem)
            VALUES (@DonId, N'Đã chọn bố cục', N'NaSmith đã chọn bố cục và hướng ánh sáng theo brief.',
                @AdminId, DATEADD(hour, 50, @NgayTao));
        END;

        IF @STT = 2
            INSERT dbo.TIEN_DO (DonId, TieuDe, GhiChu, NguoiDangId, ThoiDiem) VALUES
                (@DonId, N'Phác hình nhân vật', N'Đã dựng hình và thử hai góc nhìn.', @AdminId, DATEADD(hour, 56, @NgayTao)),
                (@DonId, N'Thử bảng màu', N'Đang thử sắc độ da và ánh sáng trước khi gửi phác thảo.', @AdminId, DATEADD(hour, 72, @NgayTao));

        IF @STT BETWEEN 4 AND 6
            INSERT dbo.TIEN_DO (DonId, TieuDe, GhiChu, NguoiDangId, ThoiDiem)
            VALUES (@DonId, N'Đang lên màu', N'Phác thảo đã được duyệt. NaSmith đang hoàn thiện màu và chất liệu.',
                @AdminId, DATEADD(hour, 98, @NgayTao));

        IF @STT = 6
            INSERT dbo.THANH_TOAN (DonId, Loai, SoTien, MaChuyenKhoan, NguoiXacNhanId, ThoiDiem)
            VALUES (@DonId, 'con_lai', @Gia - @TienCoc, N'DEMO-CONLAI', @AdminId, @NgayCapNhat);

        IF @STT < 6
            UPDATE dbo.GOI_COMMISSION SET SoSlotDangDung = SoSlotDangDung + 1 WHERE Id = @GoiId;
    END;

    SET @STT += 1;
END;

COMMIT TRANSACTION;
GO
