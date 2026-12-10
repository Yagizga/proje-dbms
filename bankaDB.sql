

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

-- Ornek sube kaydi 
IF NOT EXISTS (SELECT 1 FROM dbo.Branches WHERE branch_code = N'IST01')
BEGIN
    INSERT INTO dbo.Branches (branch_code, branch_name, city, address)
    VALUES (N'IST01', N'Kadikoy Sube', N'Istanbul', N'Caferaga Mah. Moda Cad. No: 12');
END
GO

-- Kontrol sorgusu
SELECT * FROM dbo.Branches;
GO




-- 2. ASAMA: CALISANLAR TABLOSU (Employees)
IF OBJECT_ID(N'dbo.Employees', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Employees (
        employee_id   INT IDENTITY(1,1) PRIMARY KEY,
        branch_id     INT           NOT NULL,
        full_name     NVARCHAR(120) NOT NULL,
        role          NVARCHAR(60)  NOT NULL,
        salary        DECIMAL(12,2) NOT NULL CHECK (salary >= 0),
        hire_date     DATE          NOT NULL DEFAULT CAST(GETDATE() AS DATE),
        CONSTRAINT FK_Employees_Branches
            FOREIGN KEY (branch_id) REFERENCES dbo.Branches(branch_id)
    );
END
GO

-- Ornek calisan kaydi (branch_id = 1 olan sube mevcut olmalidir)
IF NOT EXISTS (
    SELECT 1
    FROM dbo.Employees
    WHERE full_name = N'Ahmet Yilmaz' AND hire_date = '2025-03-10'
)
BEGIN
    INSERT INTO dbo.Employees (branch_id, full_name, role, salary, hire_date)
    VALUES (1, N'Ahmet Yilmaz', N'Musteri Temsilcisi', 45000.00, '2025-03-10');
END
GO

-- Kontrol sorgusu
SELECT e.employee_id, e.full_name, e.role, e.salary, e.hire_date, b.branch_name
FROM dbo.Employees e
JOIN dbo.Branches b ON e.branch_id = b.branch_id;
GO



-- 3. ASAMA: MUSTERILER TABLOSU (Customers)
IF OBJECT_ID(N'dbo.Customers', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Customers (
        customer_id          INT IDENTITY(1,1) PRIMARY KEY,
        advisor_employee_id  INT           NULL,
        national_id          CHAR(11)      NOT NULL UNIQUE,
        full_name            NVARCHAR(120) NOT NULL,
        phone                NVARCHAR(20)  NOT NULL,
        email                NVARCHAR(120) NULL,
        customer_type        NVARCHAR(20)  NOT NULL DEFAULT N'Bireysel'
            CHECK (customer_type IN (N'Bireysel', N'Kurumsal')),
        CONSTRAINT FK_Customers_Employees
            FOREIGN KEY (advisor_employee_id) REFERENCES dbo.Employees(employee_id)
    );
END
GO

-- Ornek musteri kaydi 
IF NOT EXISTS (SELECT 1 FROM dbo.Customers WHERE national_id = '12345678901')
BEGIN
    INSERT INTO dbo.Customers (advisor_employee_id, national_id, full_name, phone, email, customer_type)
    VALUES (1, '12345678901', N'Zeynep Kaya', N'05321112233', N'zeynep.kaya@example.com', N'Bireysel');
END
GO

-- Kontrol sorgusu
SELECT c.customer_id, c.national_id, c.full_name, c.phone, c.email, c.customer_type,
       e.full_name AS advisor_name
FROM dbo.Customers c
LEFT JOIN dbo.Employees e ON c.advisor_employee_id = e.employee_id;
GO




-- 4. ASAMA: HESAPLAR TABLOSU (Accounts)
IF OBJECT_ID(N'dbo.Accounts', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Accounts (
        account_id      INT           IDENTITY(1,1) PRIMARY KEY,
        customer_id     INT           NOT NULL,
        branch_id       INT           NOT NULL,
        account_number  NVARCHAR(30)  NOT NULL UNIQUE,
        account_type    NVARCHAR(30)  NOT NULL
            CHECK (account_type IN (N'Vadesiz', N'Vadeli', N'Birikim')),
        currency        CHAR(3)       NOT NULL DEFAULT 'TRY'
            CHECK (currency IN ('TRY', 'USD', 'EUR')),
        balance         DECIMAL(14,2) NOT NULL DEFAULT 0.00 CHECK (balance >= 0),
        status          NVARCHAR(20)  NOT NULL DEFAULT N'Aktif'
            CHECK (status IN (N'Aktif', N'Dondurulmus', N'Kapali')),
        opened_at       DATETIME2     NOT NULL DEFAULT SYSDATETIME(),
        CONSTRAINT FK_Accounts_Customers
            FOREIGN KEY (customer_id) REFERENCES dbo.Customers(customer_id),
        CONSTRAINT FK_Accounts_Branches
            FOREIGN KEY (branch_id) REFERENCES dbo.Branches(branch_id)
    );
END
GO

-- Ornek hesap kaydi 
IF NOT EXISTS (SELECT 1 FROM dbo.Accounts WHERE account_number = N'TR0001000001')
BEGIN
    INSERT INTO dbo.Accounts (customer_id, branch_id, account_number, account_type, currency, balance, status)
    VALUES (1, 1, N'TR0001000001', N'Vadesiz', 'TRY', 15000.00, N'Aktif');
END
GO

-- Kontrol sorgusu
SELECT a.account_id, a.account_number, a.account_type, a.currency, a.balance, a.status,
       c.full_name AS customer_name, b.branch_name
FROM dbo.Accounts a
JOIN dbo.Customers c ON a.customer_id = c.customer_id
JOIN dbo.Branches b  ON a.branch_id = b.branch_id;
GO




-- 5. ASAMA: ISLEMLER TABLOSU (Transactions)
IF OBJECT_ID(N'dbo.Transactions', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Transactions (
        transaction_id   BIGINT        IDENTITY(1,1) PRIMARY KEY,
        account_id       INT           NOT NULL,
        transaction_type NVARCHAR(20)  NOT NULL
            CHECK (transaction_type IN (N'Yatirma', N'Cekme', N'Transfer', N'Odeme')),
        amount           DECIMAL(14,2) NOT NULL CHECK (amount > 0),
        description      NVARCHAR(250) NULL,
        transaction_date DATETIME2     NOT NULL DEFAULT SYSDATETIME(),
        CONSTRAINT FK_Transactions_Accounts
            FOREIGN KEY (account_id) REFERENCES dbo.Accounts(account_id)
    );
END
GO

-- Ornek islem kaydi 
IF NOT EXISTS (
    SELECT 1
    FROM dbo.Transactions
    WHERE account_id = 1
      AND transaction_type = N'Yatirma'
      AND amount = 2500.00
      AND description = N'Ilk para yatirma ornegi'
)
BEGIN
    INSERT INTO dbo.Transactions (account_id, transaction_type, amount, description)
    VALUES (1, N'Yatirma', 2500.00, N'Ilk para yatirma ornegi');
END
GO

-- Kontrol sorgusu
SELECT t.transaction_id, a.account_number, c.full_name AS customer_name,
       t.transaction_type, t.amount, t.description, t.transaction_date
FROM dbo.Transactions t
JOIN dbo.Accounts a  ON t.account_id = a.account_id
JOIN dbo.Customers c ON a.customer_id = c.customer_id;
GO





-- 6. ASAMA: KARTLAR TABLOSU (Cards)
IF OBJECT_ID(N'dbo.Cards', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Cards (
        card_id         INT           IDENTITY(1,1) PRIMARY KEY,
        account_id      INT           NOT NULL,
        card_number     VARCHAR(19)   NOT NULL UNIQUE,
        card_type       NVARCHAR(20)  NOT NULL
            CHECK (card_type IN (N'Banka', N'Kredi')),
        card_limit      DECIMAL(14,2) NOT NULL DEFAULT 0.00 CHECK (card_limit >= 0),
        expiry_date     DATE          NOT NULL,
        status          NVARCHAR(20)  NOT NULL DEFAULT N'Aktif'
            CHECK (status IN (N'Aktif', N'Blokeli', N'Iptal')),
        created_at      DATETIME2     NOT NULL DEFAULT SYSDATETIME(),
        CONSTRAINT FK_Cards_Accounts
            FOREIGN KEY (account_id) REFERENCES dbo.Accounts(account_id)
    );
END
GO

-- Ornek kart kaydi 
IF NOT EXISTS (SELECT 1 FROM dbo.Cards WHERE card_number = '4532110022003301')
BEGIN
    INSERT INTO dbo.Cards (account_id, card_number, card_type, card_limit, expiry_date, status)
    VALUES (1, '4532110022003301', N'Banka', 15000.00, '2029-12-31', N'Aktif');
END
GO

-- Kontrol sorgusu
SELECT ca.card_id, ca.card_number, ca.card_type, ca.card_limit, ca.expiry_date, ca.status,
       a.account_number, c.full_name AS customer_name
FROM dbo.Cards ca
JOIN dbo.Accounts a  ON ca.account_id = a.account_id
JOIN dbo.Customers c ON a.customer_id = c.customer_id;
GO





-- 7. ASAMA: KREDILER TABLOSU (Loans)
IF OBJECT_ID(N'dbo.Loans', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Loans (
        loan_id         INT           IDENTITY(1,1) PRIMARY KEY,
        customer_id     INT           NOT NULL,
        loan_type       NVARCHAR(30)  NOT NULL
            CHECK (loan_type IN (N'Ihtiyac', N'Tasit', N'Konut', N'Ticari')),
        principal_amt   DECIMAL(14,2) NOT NULL CHECK (principal_amt > 0),
        interest_rate   DECIMAL(5,2)  NOT NULL CHECK (interest_rate >= 0),
        term_months     INT           NOT NULL CHECK (term_months > 0),
        status          NVARCHAR(20)  NOT NULL DEFAULT N'Aktif'
            CHECK (status IN (N'Aktif', N'Kapandi', N'Gecikmede')),
        start_date      DATE          NOT NULL DEFAULT CAST(GETDATE() AS DATE),
        CONSTRAINT FK_Loans_Customers
            FOREIGN KEY (customer_id) REFERENCES dbo.Customers(customer_id)
    );
END
GO

-- Ornek kredi kaydi (varsa tekrar eklemez)
IF NOT EXISTS (
    SELECT 1
    FROM dbo.Loans
    WHERE customer_id = 1
      AND loan_type = N'Ihtiyac'
      AND principal_amt = 100000.00
      AND term_months = 12
)
BEGIN
    INSERT INTO dbo.Loans (customer_id, loan_type, principal_amt, interest_rate, term_months, status)
    VALUES (1, N'Ihtiyac', 100000.00, 3.49, 12, N'Aktif');
END
GO

-- Kontrol sorgusu
SELECT l.loan_id, c.full_name AS customer_name, l.loan_type, l.principal_amt,
       l.interest_rate, l.term_months, l.status, l.start_date
FROM dbo.Loans l
JOIN dbo.Customers c ON l.customer_id = c.customer_id;
GO