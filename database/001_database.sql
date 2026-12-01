USE [master];
GO

IF DB_ID(N'CommissionNaSmith') IS NULL
BEGIN
    BEGIN TRY
        CREATE DATABASE [CommissionNaSmith];
    END TRY
    BEGIN CATCH
        -- Hai lần nạp đồng thời có thể cùng phát hiện database chưa tồn tại.
        IF ERROR_NUMBER() <> 1801 OR DB_ID(N'CommissionNaSmith') IS NULL
            THROW;
    END CATCH;
END;
GO
