USE [CommissionNaSmith];
GO

CREATE OR ALTER PROCEDURE dbo.sp_GioCommission_GiaHienHanh
    @GoiIds dbo.DanhSachId READONLY
AS
BEGIN
    SET NOCOUNT ON;

    SELECT g.Id, g.Ten, g.TenDanhMuc, g.Gia, g.SlotCon, g.TenTep, g.MoTaAnh
    INTO #Goi
    FROM dbo.v_GoiCommissionCongKhai AS g
    INNER JOIN @GoiIds AS ids ON ids.Id = g.Id;

    SELECT Id, Ten, TenDanhMuc, Gia, SlotCon, TenTep, MoTaAnh FROM #Goi;

    SELECT t.Id, t.GoiId, t.Ten, t.GiaThem, t.SoLuongToiDa
    FROM dbo.TUY_CHON AS t
    INNER JOIN #Goi AS g ON g.Id = t.GoiId
    WHERE t.HoatDong = 1 AND t.DaXoa = 0
    ORDER BY t.ThuTu, t.Id;
END;
GO
