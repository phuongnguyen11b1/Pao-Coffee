-- Tạo database
CREATE DATABASE PAOCOFFEE;
USE PAOCOFFEE;

-- Bảng Người dùng (Users)
CREATE TABLE Users (
    UserID INT PRIMARY KEY IDENTITY(1,1),
    Phone NVARCHAR(20) NOT NULL UNIQUE,
    Password NVARCHAR(100) NOT NULL,
    FullName NVARCHAR(100) NOT NULL,
    Role NVARCHAR(20) NOT NULL,
    CreatedAt DATETIME DEFAULT GETDATE(),
    IsActive BIT DEFAULT 1
);
ALTER TABLE Users
ADD
    BirthDate DATE NULL,
    Gender NVARCHAR(10) NULL;


-- Bảng Danh mục (Categories)
CREATE TABLE Categories (
    CategoryID INT PRIMARY KEY IDENTITY(1,1),
    Name NVARCHAR(100) NOT NULL,
    CreatedAt DATETIME DEFAULT GETDATE()
);

-- Bảng Sản phẩm (Products)
CREATE TABLE Products (
    ProductID INT PRIMARY KEY IDENTITY(1,1),
    CategoryID INT FOREIGN KEY REFERENCES Categories(CategoryID),
    Name NVARCHAR(100) NOT NULL,
    Price DECIMAL(18,2) NOT NULL,
    ImageURL NVARCHAR(MAX),
    BestSeller BIT DEFAULT 0,
    CreatedAt DATETIME DEFAULT GETDATE()
);

-- Bảng Bàn (Tables)
CREATE TABLE Tables (
    TableID INT PRIMARY KEY IDENTITY(1,1),
    Name NVARCHAR(50) NOT NULL,
    Location NVARCHAR(100),
    QRCode NVARCHAR(MAX),
    Status NVARCHAR(20) DEFAULT 'Available',
    CreatedAt DATETIME DEFAULT GETDATE()
);

-- Bảng Đơn hàng (Orders)
CREATE TABLE Orders (
    OrderID INT PRIMARY KEY IDENTITY(1,1),
    TableID INT FOREIGN KEY REFERENCES Tables(TableID),
    CustomerName NVARCHAR(100) NOT NULL,
    CustomerPhone NVARCHAR(20) NOT NULL,
    Notes NVARCHAR(MAX),
    Status NVARCHAR(20) DEFAULT 'Pending',
    OrderType NVARCHAR(20) DEFAULT 'Tại quán',
    CreatedAt DATETIME DEFAULT GETDATE(),
);

ALTER TABLE Orders
ADD ConfirmedAt DATETIME NULL,
    PreparingAt DATETIME NULL,
    ServedAt DATETIME NULL,
    PaidAt DATETIME NULL,
    CancelledAt DATETIME NULL,
	CompletedAt DATETIME NULL;

ALTER TABLE Orders ADD UpdatedAt DATETIME NULL;

-- Bảng Chi tiết đơn hàng
CREATE TABLE OrderDetails (
    DetailID INT PRIMARY KEY IDENTITY(1,1),
    OrderID INT FOREIGN KEY REFERENCES Orders(OrderID),
    ProductID INT FOREIGN KEY REFERENCES Products(ProductID),
    Quantity INT NOT NULL,
    Price DECIMAL(18,2) NOT NULL,
    Notes NVARCHAR(MAX)
);

-- Bảng Thanh toán
CREATE TABLE Payments (
    PaymentID INT PRIMARY KEY IDENTITY(1,1),
    OrderID INT FOREIGN KEY REFERENCES Orders(OrderID),
    Amount DECIMAL(18,2) NOT NULL,
    PaymentMethod NVARCHAR(50),
    PaymentStatus NVARCHAR(20) DEFAULT 'PayPending',
    QRCode NVARCHAR(MAX),
    BankAccount NVARCHAR(50),
    BankName NVARCHAR(100),
    CreatedAt DATETIME DEFAULT GETDATE()
);


-- Bảng Thống kê
CREATE TABLE Statistic (
    StatID INT PRIMARY KEY IDENTITY(1,1),
    Date DATE NOT NULL,
    TotalOrders INT DEFAULT 0,
    TotalRevenue DECIMAL(18,2) DEFAULT 0,
    CashRevenue DECIMAL(18,2) DEFAULT 0,
    TransferRevenue DECIMAL(18,2) DEFAULT 0,
    PopularProducts NVARCHAR(MAX),
    CreatedAt DATETIME DEFAULT GETDATE()
);

-- Chỉ mục
CREATE INDEX IX_Orders_TableID ON Orders(TableID);
CREATE INDEX IX_Orders_Status ON Orders(Status);
CREATE INDEX IX_Orders_CreatedAt ON Orders(CreatedAt);
CREATE INDEX IX_Products_CategoryID ON Products(CategoryID);
CREATE INDEX IX_OrderDetails_OrderID ON OrderDetails(OrderID);
CREATE INDEX IX_OrderDetails_ProductID ON OrderDetails(ProductID);
CREATE INDEX IX_Payments_OrderID ON Payments(OrderID);
CREATE INDEX IX_Statistic_Date ON Statistic(Date);

-- Ràng buộc CHECK
ALTER TABLE Orders
ADD CONSTRAINT CK_Orders_Status 
CHECK (Status IN ('Pending', 'Confirmed', 'Preparing', 'Served', 'Completed', 'Cancelled'));

ALTER TABLE Orders
ADD CONSTRAINT CK_Orders_OrderType
CHECK (OrderType IN ('Tại quán', 'Take away'));

ALTER TABLE Payments
ADD CONSTRAINT CK_Payments_PaymentStatus
CHECK (PaymentStatus IN ('Pending', 'Completed', 'Failed'));


-- Stored Procedure: Tạo đơn hàng mới
GO
CREATE PROCEDURE sp_CreateOrder
    @TableID INT,
    @CustomerName NVARCHAR(100),
    @CustomerPhone NVARCHAR(20),
    @Notes NVARCHAR(MAX) = NULL,
    @OrderType NVARCHAR(20) = 'Tại quán'
AS
BEGIN
    INSERT INTO Orders (TableID, CustomerName, CustomerPhone, Notes, OrderType)
    VALUES (@TableID, @CustomerName, @CustomerPhone, @Notes, @OrderType)
    
    RETURN SCOPE_IDENTITY()
END;

-- Stored Procedure: Cập nhật trạng thái đơn hàng
GO
CREATE PROCEDURE sp_UpdateOrderStatus
    @OrderID INT,
    @Status NVARCHAR(20)
AS
BEGIN
    UPDATE Orders
    SET Status = @Status,
        UpdatedAt = GETDATE()
    WHERE OrderID = @OrderID
END;

-- Stored Procedure: Thống kê doanh thu theo ngày
GO
CREATE PROCEDURE sp_GetDailyStatistics
    @Date DATE
AS
BEGIN
    SELECT 
        COUNT(DISTINCT o.OrderID) as TotalOrders,
        SUM(p.Amount) as TotalRevenue,
        SUM(CASE WHEN p.PaymentMethod = 'Cash' THEN p.Amount ELSE 0 END) as CashRevenue,
        SUM(CASE WHEN p.PaymentMethod = 'Transfer' THEN p.Amount ELSE 0 END) as TransferRevenue,
        (
            SELECT TOP 5 
                p.Name + ' (' + CAST(SUM(od.Quantity) as NVARCHAR) + ')' as ProductInfo
            FROM OrderDetails od
            JOIN Products p ON od.ProductID = p.ProductID
            JOIN Orders o2 ON od.OrderID = o2.OrderID
            WHERE CAST(o2.CreatedAt AS DATE) = @Date
            AND o2.Status = 'Completed'
            GROUP BY p.Name
            ORDER BY SUM(od.Quantity) DESC
            FOR JSON PATH
        ) as PopularProducts
    FROM Orders o
    JOIN Payments p ON o.OrderID = p.OrderID
    WHERE CAST(o.CreatedAt AS DATE) = @Date
    AND o.Status = 'Completed'
END;

SET IDENTITY_INSERT Categories ON;

SET IDENTITY_INSERT Categories OFF;

--Them du lieu vao database 
--Danh muc sp
INSERT INTO Categories (Name, CreatedAt) VALUES (N'Cà phê phin', GETDATE()); --1
INSERT INTO Categories (Name, CreatedAt) VALUES (N'Cà phê máy', GETDATE()); --2
INSERT INTO Categories (Name, CreatedAt) VALUES (N'Sữa chua', GETDATE()); --3
INSERT INTO Categories (Name, CreatedAt) VALUES (N'Trà', GETDATE()); --4
INSERT INTO Categories (Name, CreatedAt) VALUES (N'Nước ép', GETDATE()); --5
INSERT INTO Categories (Name, CreatedAt) VALUES (N'Sinh tố', GETDATE()); --6
INSERT INTO Categories (Name, CreatedAt) VALUES (N'Đồ ăn vặt', GETDATE()); --7



--San pham
--Ca phe phin
INSERT INTO Products (Name, Price, CategoryID, ImageURL, BestSeller, CreatedAt)
VALUES (N'Cà phê phin nâu', 35000, 1, 'https://imgur.com/RcipyPW.jpg', 0, GETDATE());
INSERT INTO Products (Name, Price, CategoryID, ImageURL, BestSeller, CreatedAt)
VALUES (N'Cà phê phin đen', 35000, 1, 'https://i.imgur.com/DFxQBtq.jpg', 0, GETDATE());
INSERT INTO Products (Name, Price, CategoryID, ImageURL, BestSeller, CreatedAt)
VALUES (N'Sữa đá Sài Gòn', 30000, 1, 'https://imgur.com/Mpfo86J.jpg', 0, GETDATE());
INSERT INTO Products (Name, Price, CategoryID, ImageURL, BestSeller, CreatedAt)
VALUES (N'Bạc xỉu', 35000, 1, 'https://imgur.com/M2eu4pH.jpg', 0, GETDATE());
INSERT INTO Products (Name, Price, CategoryID, ImageURL, BestSeller, CreatedAt)
VALUES (N'Cà phê muối', 35000, 1, 'https://imgur.com/GJdgLDU.jpg', 0, GETDATE());
INSERT INTO Products (Name, Price, CategoryID, ImageURL, BestSeller, CreatedAt)
VALUES (N'Ca cao', 35000, 1, 'https://imgur.com/FDKcB0o.jpg', 0, GETDATE());
INSERT INTO Products (Name, Price, CategoryID, ImageURL, BestSeller, CreatedAt)
VALUES (N'Cà phê cốt dừa', 40000, 1, 'https://imgur.com/Oeito6R.jpg', 0, GETDATE());
--Ca phe may
INSERT INTO Products (Name, Price, CategoryID, ImageURL, BestSeller, CreatedAt)
VALUES (N'Expresso', 30000, 2, 'https://imgur.com/ox8f8no.jpg', 0, GETDATE());
INSERT INTO Products (Name, Price, CategoryID, ImageURL, BestSeller, CreatedAt)
VALUES (N'Americano', 35000, 2, 'https://imgur.com/6OkRumi.jpg', 0, GETDATE());
INSERT INTO Products (Name, Price, CategoryID, ImageURL, BestSeller, CreatedAt)
VALUES (N'Capuchino', 45000, 2, 'https://imgur.com/WYny2PD.jpg', 0, GETDATE());
INSERT INTO Products (Name, Price, CategoryID, ImageURL, BestSeller, CreatedAt)
VALUES (N'Mocha', 45000, 2, 'https://imgur.com/go4TerX.jpg', 0, GETDATE());
--Sua chua
INSERT INTO Products (Name, Price, CategoryID, ImageURL, BestSeller, CreatedAt)
VALUES (N'Sữa chua đánh đá', 30000, 3, 'https://imgur.com/rXhsn3y.jpg', 0, GETDATE());
INSERT INTO Products (Name, Price, CategoryID, ImageURL, BestSeller, CreatedAt)
VALUES (N'Sữa chua đánh đá cà phê', 35000, 3, 'https://imgur.com/q8D5xwC.jpg', 0, GETDATE());
INSERT INTO Products (Name, Price, CategoryID, ImageURL, BestSeller, CreatedAt)
VALUES (N'Sữa chua dâu tây', 35000, 3, 'https://imgur.com/oVOhAJm.jpg', 0, GETDATE());
INSERT INTO Products (Name, Price, CategoryID, ImageURL, BestSeller, CreatedAt)
VALUES (N'Sữa chua việt quất', 35000, 3, 'https://imgur.com/Lgf8Tac.jpg', 0, GETDATE());
INSERT INTO Products (Name, Price, CategoryID, ImageURL, BestSeller, CreatedAt)
VALUES (N'Hoa quả dầm sữa chua', 40000, 3, 'https://imgur.com/0pWkXGe.jpg', 0, GETDATE());
--Tra
INSERT INTO Products (Name, Price, CategoryID, ImageURL, BestSeller, CreatedAt)
VALUES (N'Trà gừng mật ong', 25000, 4, 'https://imgur.com/nZu5Hiq.jpg', 0, GETDATE());
INSERT INTO Products (Name, Price, CategoryID, ImageURL, BestSeller, CreatedAt)
VALUES (N'Trà chanh nha đam', 25000, 4, 'https://imgur.com/JGAxMmJ.jpg', 0, GETDATE());
INSERT INTO Products (Name, Price, CategoryID, ImageURL, BestSeller, CreatedAt)
VALUES (N'Trà ổi hồng', 30000, 4, 'https://imgur.com/mpVVzvG.jpg', 0, GETDATE());
INSERT INTO Products (Name, Price, CategoryID, ImageURL, BestSeller, CreatedAt)
VALUES (N'Trà đào cam sả', 35000, 4, 'https://imgur.com/07m6dxu.jpg', 0, GETDATE());
-- Nuoc ep
INSERT INTO Products (Name, Price, CategoryID, ImageURL, BestSeller, CreatedAt)
VALUES (N'Nước chanh', 25000, 5, 'https://imgur.com/khAsDEr.jpg', 0, GETDATE());
INSERT INTO Products (Name, Price, CategoryID, ImageURL, BestSeller, CreatedAt)
VALUES (N'Nước cam vắt', 30000, 5, 'https://imgur.com/H6722VT.jpg', 0, GETDATE());
INSERT INTO Products (Name, Price, CategoryID, ImageURL, BestSeller, CreatedAt)
VALUES (N'Nước ép dứa', 30000, 5, 'https://imgur.com/cAb7nSG.jpg', 0, GETDATE());
INSERT INTO Products (Name, Price, CategoryID, ImageURL, BestSeller, CreatedAt)
VALUES (N'Nước ép táo', 30000, 5, 'https://imgur.com/pMSe8UE.jpg', 0, GETDATE());
INSERT INTO Products (Name, Price, CategoryID, ImageURL, BestSeller, CreatedAt)
VALUES (N'Nước ép dưa hấu', 30000, 5, 'https://imgur.com/1tzjT4l.jpg', 0, GETDATE());
INSERT INTO Products (Name, Price, CategoryID, ImageURL, BestSeller, CreatedAt)
VALUES (N'Nước ép chanh leo', 30000, 5, 'https://imgur.com/3MThPCN.jpg', 0, GETDATE());
INSERT INTO Products (Name, Price, CategoryID, ImageURL, BestSeller, CreatedAt)
VALUES (N'Nước ép lựu', 35000, 5, 'https://imgur.com/6L8W6SI.jpg', 0, GETDATE());
INSERT INTO Products (Name, Price, CategoryID, ImageURL, BestSeller, CreatedAt)
VALUES (N'Nước ép cà rốt', 35000, 5, 'https://imgur.com/nXtEAE2.jpg', 0, GETDATE());
INSERT INTO Products (Name, Price, CategoryID, ImageURL, BestSeller, CreatedAt)
VALUES (N'Nước dừa tươi', 35000, 5, 'https://imgur.com/ZN8E0Ox.jpg', 0, GETDATE());
INSERT INTO Products (Name, Price, CategoryID, ImageURL, BestSeller, CreatedAt)
VALUES (N'Nước ép dứa chanh leo', 40000, 5, 'https://imgur.com/ul7j0bC.jpg', 0, GETDATE());
INSERT INTO Products (Name, Price, CategoryID, ImageURL, BestSeller, CreatedAt)
VALUES (N'Nước ép táo dứa', 40000, 5, 'https://imgur.com/naAtMHf.jpg', 0, GETDATE());
INSERT INTO Products (Name, Price, CategoryID, ImageURL, BestSeller, CreatedAt)
VALUES (N'Nước ép cam cà rốt', 40000, 5, 'https://imgur.com/7YLALWD.jpg', 0, GETDATE());
--Sinh to
INSERT INTO Products (Name, Price, CategoryID, ImageURL, BestSeller, CreatedAt)
VALUES (N'Sinh tố dưa hấu', 35000, 6, 'https://imgur.com/MataHzt.jpg', 0, GETDATE());
INSERT INTO Products (Name, Price, CategoryID, ImageURL, BestSeller, CreatedAt)
VALUES (N'Sinh tố xoài', 35000, 6, 'https://imgur.com/0bTI0kG.jpg', 0, GETDATE());
INSERT INTO Products (Name, Price, CategoryID, ImageURL, BestSeller, CreatedAt)
VALUES (N'Sinh tố bơ', 40000, 6, 'https://imgur.com/lnkg8ZE.jpg', 0, GETDATE());
INSERT INTO Products (Name, Price, CategoryID, ImageURL, BestSeller, CreatedAt)
VALUES (N'Sinh tố mãng cầu', 40000, 6, 'https://imgur.com/HPruqPq.jpg', 0, GETDATE());
INSERT INTO Products (Name, Price, CategoryID, ImageURL, BestSeller, CreatedAt)
VALUES (N'Chanh tuyết', 40000, 6, 'https://imgur.com/dEQkqQ1.jpg', 0, GETDATE());
INSERT INTO Products (Name, Price, CategoryID, ImageURL, BestSeller, CreatedAt)
VALUES (N'Chanh leo tuyết', 40000, 6, 'https://imgur.com/VTFLOph.jpg', 0, GETDATE());
INSERT INTO Products (Name, Price, CategoryID, ImageURL, BestSeller, CreatedAt)
VALUES (N'Sinh tố sầu riêng', 40000, 6, 'https://imgur.com/s7FO72E.jpg', 0, GETDATE());
INSERT INTO Products (Name, Price, CategoryID, ImageURL, BestSeller, CreatedAt)
VALUES (N'Sinh tố chanh leo xoài', 45000, 6, 'https://imgur.com/f5cOgKH.jpg', 0, GETDATE());
INSERT INTO Products (Name, Price, CategoryID, ImageURL, BestSeller, CreatedAt)
VALUES (N'Sinh tố bơ sầu riêng', 45000, 6, 'https://imgur.com/W0svaLq.jpg', 0, GETDATE());
INSERT INTO Products (Name, Price, CategoryID, ImageURL, BestSeller, CreatedAt)
VALUES (N'Sinh tố bơ mãng cầu', 45000, 6, 'https://imgur.com/1r6JglN.jpg', 0, GETDATE());
INSERT INTO Products (Name, Price, CategoryID, ImageURL, BestSeller, CreatedAt)
VALUES (N'Soda dâu tây', 30000, 6, 'https://imgur.com/l7EKFbc.jpg', 0, GETDATE());
INSERT INTO Products (Name, Price, CategoryID, ImageURL, BestSeller, CreatedAt)
VALUES (N'Soda bạc hà', 30000, 6, 'https://imgur.com/KFH6hgv.jpg', 0, GETDATE());
-- Do an vat
INSERT INTO Products (Name, Price, CategoryID, ImageURL, BestSeller, CreatedAt)
VALUES (N'Hướng dương mộc', 30000, 7, 'https://imgur.com/6oePpcp.jpg', 0, GETDATE());
INSERT INTO Products (Name, Price, CategoryID, ImageURL, BestSeller, CreatedAt)
VALUES (N'Hướng dương vị dừa', 25000, 7, 'https://imgur.com/QD66fNS.jpg', 0, GETDATE());
INSERT INTO Products (Name, Price, CategoryID, ImageURL, BestSeller, CreatedAt)
VALUES (N'Hướng dương vị óc chó', 25000, 7, 'https://imgur.com/dGCg3oC.jpg', 0, GETDATE());
INSERT INTO Products (Name, Price, CategoryID, ImageURL, BestSeller, CreatedAt)
VALUES (N'Bò khô sợi', 35000, 7, 'https://imgur.com/MZ5FJTJ.jpg', 0, GETDATE());
INSERT INTO Products (Name, Price, CategoryID, ImageURL, BestSeller, CreatedAt)
VALUES (N'Khô gà lá chanh', 35000, 7, 'https://imgur.com/lMlFTmR.jpg', 0, GETDATE());
INSERT INTO Products (Name, Price, CategoryID, ImageURL, BestSeller, CreatedAt)
VALUES (N'Khô heo cháy tỏi', 35000, 7, 'https://imgur.com/255Gulx.jpg', 0, GETDATE());
INSERT INTO Products (Name, Price, CategoryID, ImageURL, BestSeller, CreatedAt)
VALUES (N'Thịt trâu khô gác bếp', 85000, 7, 'https://imgur.com/1lA6yoH.jpg', 0, GETDATE());
INSERT INTO Products (Name, Price, CategoryID, ImageURL, BestSeller, CreatedAt)
VALUES (N'Thịt lợn khô gác bếp', 65000, 7, 'https://imgur.com/6JHC6ss.jpg', 0, GETDATE());

INSERT INTO Users (Phone, Password, FullName, Role, IsActive)
VALUES ('0982114572', '123456', N'Nguyen Hanh Phuong', 'Admin', '1');

SELECT * FROM Users
SELECT * FROM Tables
SELECT * FROM Categories
SELECT * FROM Products
SELECT * FROM Orders
SELECT * FROM OrderDetails
SELECT * FROM Payments
SELECT * FROM Statistic

UPDATE Users
SET Gender = N'Nữ'
WHERE UserID = 1;



DELETE FROM Orders;
DBCC CHECKIDENT ('Orders', RESEED, 0);

DELETE FROM OrderDetails;
DBCC CHECKIDENT ('OrderDetails', RESEED, 0);

DELETE FROM Payments;
DBCC CHECKIDENT ('Payments', RESEED, 0);

DELETE FROM Statistic;
DBCC CHECKIDENT ('Statistic', RESEED, 0);

DELETE FROM Users;
DBCC CHECKIDENT ('Users', RESEED, 0);

/* DELETE FROM Tables;
DBCC CHECKIDENT ('Tables', RESEED, 0);*/


/* DELETE FROM Categories;
DBCC CHECKIDENT ('Categories', RESEED, 0); */

/* DELETE FROM Products;
DBCC CHECKIDENT ('Products', RESEED, 0); 
ALTER TABLE Products ALTER COLUMN ImageURL NVARCHAR(255) NULL; */




