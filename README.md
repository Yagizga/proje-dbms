# Banka Veritabanı Sistemi

SQL Server Express kullanılarak geliştirilmiş, ilişkisel bütünlük ve işlem güvenliği (`TRANSACTION`) esaslarına dayanan 7 tablolu banka veritabanı projesi.

## Proje Özeti ve Mimari

Bu proje; şube, çalışan, müşteri, hesap, para hareketi, kart ve kredi süreçlerini normalleştirilmiş bir veritabanı şeması üzerinde yönetmek amacıyla tasarlanmıştır. Tablolar arasındaki ilişkiler yabancı anahtar (`FOREIGN KEY`) kısıtlamalarıyla korunur; para yatırma, çekme ve transfer işlemleri ise bakiye tutarlılığını sağlamak için `BEGIN TRANSACTION` / `COMMIT TRANSACTION` blokları içinde kurgulanmıştır.

### Veritabanı Şeması ve Tablolar

1. **Branches (Şubeler):** Banka şubelerinin temel iletişim ve konum bilgilerini tutar (`branch_id`, `branch_code`, `branch_name`, `city`, `address`).
2. **Employees (Çalışanlar):** Şubelere bağlı personelin görev, maaş ve işe giriş bilgilerini saklar (`employee_id`, `branch_id`, `full_name`, `role`, `salary`, `hire_date`).
3. **Customers (Müşteriler):** Bireysel ve kurumsal müşterilerin kimlik, iletişim ve danışman bilgilerini barındırır (`customer_id`, `advisor_employee_id`, `national_id`, `full_name`, `phone`, `email`, `customer_type`).
4. **Accounts (Hesaplar):** Müşteri ve şube ilişkisiyle açılan hesapların IBAN, tip, para birimi, bakiye ve durum verilerini yönetir (`account_id`, `customer_id`, `branch_id`, `iban`, `account_type`, `currency`, `balance`, `status`, `created_at`).
5. **Transactions (İşlemler):** Hesaplar arası transferler ile yatırma/çekme hareketlerini tarih ve açıklama detaylarıyla kaydeder (`transaction_id`, `account_id`, `target_account_id`, `tx_type`, `amount`, `tx_date`, `description`).
6. **Cards (Kartlar):** Hesaplara tanımlanan kartların maskelenmiş numara, tür, limit, son kullanma tarihi ve aktiflik durumunu tutar (`card_id`, `account_id`, `card_number_masked`, `card_type`, `credit_limit`, `expiry_date`, `is_active`).
7. **Loans (Krediler):** Müşterilere sunulan kredilerin ana para, faiz oranı, kalan bakiye ve durum bilgilerini takip eder (`loan_id`, `customer_id`, `branch_id`, `loan_type`, `principal_amount`, `interest_rate`, `remaining_balance`, `status`).

## Kullanım Kılavuzu

Aşağıdaki örnek sorgular SQL Server Management Studio (SSMS) veya SQL Server Express üzerinde çalıştırılmak üzere hazırlanmıştır. Silme işlemlerinde yabancı anahtar (`FOREIGN KEY`) bağımlılıkları nedeniyle bağlı kayıtların önce temizlenmesi gerekir.

### Temel İşlemler

#### Şube Ekleme

```sql
INSERT INTO dbo.Branches (branch_code, branch_name, city, address)
VALUES (N'IST01', N'Kadikoy Sube', N'Istanbul', N'Caferaga Mah. Moda Cad. No: 12');
```

#### Şube Verisi Güncelleme

```sql
UPDATE dbo.Branches
SET branch_name = N'Kadikoy Merkez Sube',
    address = N'Caferaga Mah. Bahariye Cad. No: 45'
WHERE branch_id = 1;
```

#### Hesap Ekleme

```sql
INSERT INTO dbo.Accounts (customer_id, branch_id, iban, account_type, currency, balance, status)
VALUES (1, 1, 'TR330006100519786457841326', N'Vadesiz', 'TRY', 0.00, N'Aktif');
```

#### Para Ekleme (Yatırma İşlemi)

```sql
BEGIN TRANSACTION;

UPDATE dbo.Accounts
SET balance = balance + 2500.00
WHERE account_id = 1;

INSERT INTO dbo.Transactions (account_id, tx_type, amount, description)
VALUES (1, N'Yatirma', 2500.00, N'Vezne para yatirma');

COMMIT TRANSACTION;
```

#### Hesap Güncelleme

```sql
UPDATE dbo.Accounts
SET account_type = N'Vadeli',
    status = N'Aktif'
WHERE account_id = 1;
```

#### Hesap Silme

```sql
DELETE FROM dbo.Transactions WHERE account_id = 1;
DELETE FROM dbo.Cards WHERE account_id = 1;
DELETE FROM dbo.Accounts WHERE account_id = 1;
```

## Tüm Tablolar İçin CRUD Komutları

### 1. Branches (Şubeler)

```sql
INSERT INTO dbo.Branches (branch_code, branch_name, city, address)
VALUES (N'IST01', N'Kadikoy Sube', N'Istanbul', N'Caferaga Mah. Moda Cad. No: 12');

SELECT * FROM dbo.Branches;

UPDATE dbo.Branches
SET branch_name = N'Kadikoy Merkez Sube',
    address = N'Caferaga Mah. Bahariye Cad. No: 45'
WHERE branch_id = 1;

DELETE FROM dbo.Branches
WHERE branch_id = 1;
```

### 2. Employees (Çalışanlar)

```sql
INSERT INTO dbo.Employees (branch_id, full_name, role, salary, hire_date)
VALUES (1, N'Ahmet Yilmaz', N'Musteri Temsilcisi', 45000.00, '2025-03-10');

SELECT e.employee_id, e.full_name, e.role, e.salary, e.hire_date, b.branch_name
FROM dbo.Employees e
JOIN dbo.Branches b ON e.branch_id = b.branch_id;

UPDATE dbo.Employees
SET role = N'Kidemli Musteri Temsilcisi',
    salary = salary * 1.15
WHERE employee_id = 1;

DELETE FROM dbo.Employees
WHERE employee_id = 1;
```

### 3. Customers (Müşteriler)

```sql
INSERT INTO dbo.Customers (advisor_employee_id, national_id, full_name, phone, email, customer_type)
VALUES (1, '12345678901', N'Zeynep Kaya', N'05321112233', N'zeynep.kaya@example.com', N'Bireysel');

SELECT c.customer_id, c.national_id, c.full_name, c.phone, c.email, c.customer_type,
       e.full_name AS advisor_name
FROM dbo.Customers c
LEFT JOIN dbo.Employees e ON c.advisor_employee_id = e.employee_id;

UPDATE dbo.Customers
SET phone = N'05329998877',
    email = N'zeynep.yeni@example.com',
    advisor_employee_id = 1
WHERE customer_id = 1;

DELETE FROM dbo.Customers
WHERE customer_id = 1;
```

### 4. Accounts (Hesaplar)

```sql
INSERT INTO dbo.Accounts (customer_id, branch_id, iban, account_type, currency, balance, status)
VALUES (1, 1, 'TR330006100519786457841326', N'Vadesiz', 'TRY', 0.00, N'Aktif');

SELECT a.account_id, c.full_name AS customer_name, b.branch_name,
       a.iban, a.account_type, a.currency, a.balance, a.status, a.created_at
FROM dbo.Accounts a
JOIN dbo.Customers c ON a.customer_id = c.customer_id
JOIN dbo.Branches b ON a.branch_id = b.branch_id;

UPDATE dbo.Accounts
SET account_type = N'Vadeli',
    status = N'Aktif'
WHERE account_id = 1;

DELETE FROM dbo.Transactions WHERE account_id = 1 OR target_account_id = 1;
DELETE FROM dbo.Cards WHERE account_id = 1;
DELETE FROM dbo.Accounts WHERE account_id = 1;
```

### 5. Transactions (İşlemler)

```sql
BEGIN TRANSACTION;
UPDATE dbo.Accounts SET balance = balance + 2500.00 WHERE account_id = 1;
INSERT INTO dbo.Transactions (account_id, tx_type, amount, description)
VALUES (1, N'Yatirma', 2500.00, N'Vezne para yatirma');
COMMIT TRANSACTION;

BEGIN TRANSACTION;
UPDATE dbo.Accounts SET balance = balance - 1000.00 WHERE account_id = 1 AND balance >= 1000.00;
INSERT INTO dbo.Transactions (account_id, tx_type, amount, description)
VALUES (1, N'Cekme', 1000.00, N'ATM para cekme');
COMMIT TRANSACTION;

BEGIN TRANSACTION;
UPDATE dbo.Accounts SET balance = balance - 500.00 WHERE account_id = 1 AND balance >= 500.00;
UPDATE dbo.Accounts SET balance = balance + 500.00 WHERE account_id = 2;
INSERT INTO dbo.Transactions (account_id, target_account_id, tx_type, amount, description)
VALUES (1, 2, N'Transfer', 500.00, N'Hesaplar arasi transfer');
COMMIT TRANSACTION;

SELECT t.transaction_id, t.tx_type, t.amount, t.tx_date, t.description,
       a1.iban AS source_iban, a2.iban AS target_iban
FROM dbo.Transactions t
JOIN dbo.Accounts a1 ON t.account_id = a1.account_id
LEFT JOIN dbo.Accounts a2 ON t.target_account_id = a2.account_id
ORDER BY t.tx_date DESC;

UPDATE dbo.Transactions
SET description = N'Guncellenmis islem aciklamasi'
WHERE transaction_id = 1;

DELETE FROM dbo.Transactions
WHERE transaction_id = 1;
```

### 6. Cards (Kartlar)

```sql
INSERT INTO dbo.Cards (account_id, card_number_masked, card_type, credit_limit, expiry_date, is_active)
VALUES (1, '4543 **** **** 1234', N'Kredi', 25000.00, '2029-12-31', 1);

SELECT cd.card_id, cd.card_number_masked, cd.card_type, cd.credit_limit,
       cd.expiry_date, cd.is_active, a.iban, c.full_name AS customer_name
FROM dbo.Cards cd
JOIN dbo.Accounts a ON cd.account_id = a.account_id
JOIN dbo.Customers c ON a.customer_id = c.customer_id;

UPDATE dbo.Cards
SET credit_limit = 35000.00,
    is_active = 1
WHERE card_id = 1;

UPDATE dbo.Cards
SET is_active = 0
WHERE card_id = 1;

DELETE FROM dbo.Cards
WHERE card_id = 1;
```

### 7. Loans (Krediler)

```sql
INSERT INTO dbo.Loans (customer_id, branch_id, loan_type, principal_amount, interest_rate, remaining_balance, status)
VALUES (1, 1, N'Ihtiyac Kredisi', 100000.00, 3.49, 100000.00, N'Aktif');

SELECT l.loan_id, c.full_name AS customer_name, b.branch_name, l.loan_type,
       l.principal_amount, l.interest_rate, l.remaining_balance, l.status
FROM dbo.Loans l
JOIN dbo.Customers c ON l.customer_id = c.customer_id
JOIN dbo.Branches b ON l.branch_id = b.branch_id;

UPDATE dbo.Loans
SET remaining_balance = remaining_balance - 10000.00,
    status = CASE WHEN remaining_balance - 10000.00 <= 0 THEN N'Kapandi' ELSE N'Aktif' END
WHERE loan_id = 1;

UPDATE dbo.Loans
SET status = N'Gecikmede'
WHERE loan_id = 1;

DELETE FROM dbo.Loans
WHERE loan_id = 1;
```