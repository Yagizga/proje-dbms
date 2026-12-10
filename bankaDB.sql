

-- Veritabani yoksa olustur
IF DB_ID(N'bankaDB') IS NULL
BEGIN
    CREATE DATABASE bankaDB;
END
GO

USE bankaDB;
GO

-- 1. ASAMA: SUBELER TABLOSU (Branches)
IF OBJECT_ID(N'dbo.Branches', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Branches (
        branch_id     INT IDENTITY(1,1) PRIMARY KEY,
        branch_code   NVARCHAR(20)  NOT NULL UNIQUE,
        branch_name   NVARCHAR(100) NOT NULL,
        city          NVARCHAR(50)  NOT NULL,
        address       NVARCHAR(250) NOT NULL
    );
END
GO

-- Ornek sube kaydi (varsa tekrar eklemez)
IF NOT EXISTS (SELECT 1 FROM dbo.Branches WHERE branch_code = N'IST01')
BEGIN
    INSERT INTO dbo.Branches (branch_code, branch_name, city, address)
    VALUES (N'IST01', N'Kadikoy Sube', N'Istanbul', N'Caferaga Mah. Moda Cad. No: 12');
END
GO

-- Kontrol sorgusu
SELECT * FROM dbo.Branches;
GO