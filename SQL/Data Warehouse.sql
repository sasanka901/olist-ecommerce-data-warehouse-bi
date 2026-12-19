-- Create database
CREATE DATABASE RetailDW;
GO

-- Select the database
USE RetailDW;
GO

-- Create data warehouse schema
CREATE SCHEMA dw;
GO

-- Create dimesion tables
CREATE TABLE dw.DimDate (
    DateKey INT IDENTITY(1,1) PRIMARY KEY,
    FullDate DATE UNIQUE,
    Year SMALLINT,
    Month TINYINT,
    Day TINYINT
);

CREATE TABLE dw.DimCustomer (
CustomerKey INT IDENTITY(1,1) PRIMARY KEY,
CustomerId VARCHAR(50) NOT NULL,
ZipCodePrefix VARCHAR(50),
City VARCHAR(50),
State VARCHAR(50)
);

CREATE TABLE dw.DimSeller (
SellerKey INT IDENTITY(1,1) PRIMARY KEY,
SellerId VARCHAR(50) NOT NULL,
ZipCode VARCHAR(50),
City VARCHAR(50),
State VARCHAR(50)
);

CREATE TABLE dw.DimProduct (
ProductKey INT IDENTITY(1,1) PRIMARY KEY,
ProductId VARCHAR(100) NOT NULL,
Category NVARCHAR(100) NOT NULL
);

-- Create fact tables
CREATE TABLE dw.FactOrders (
OrderKey INT IDENTITY(1,1) PRIMARY KEY,
OrderId VARCHAR(50) NOT NULL UNIQUE,
CustomerKey INT NOT NULL,

PurchaseDateKey INT NOT NULL,
PurchaseApprovalDateKey INT,
HandedDeliveryServiceDateKey INT,
DeliveredDateKey INT,
EstimatedDeliveryDateKey INT,
Status VARCHAR(50) NOT NULL,
FOREIGN KEY (CustomerKey)
REFERENCES dw.DimCustomer(CustomerKey),


FOREIGN KEY (PurchaseDateKey)
REFERENCES dw.DimDate(DateKey),

FOREIGN KEY (PurchaseApprovalDateKey)
REFERENCES dw.DimDate(DateKey),

FOREIGN KEY (HandedDeliveryServiceDateKey)
REFERENCES dw.DimDate(DateKey),

FOREIGN KEY (DeliveredDateKey)
REFERENCES dw.DimDate(DateKey),

FOREIGN KEY (EstimatedDeliveryDateKey)
REFERENCES dw.DimDate(DateKey)
);

CREATE TABLE dw.FactOrderItems (
OrderItemKey INT IDENTITY(1,1) PRIMARY KEY,
OrderKey INT NOT NULL,
ProductKey INT NOT NULL,
SellerKey INT NOT NULL,
Quantity INT NOT NULL,
TotalPrice DECIMAL(18,2) NOT NULL,
TotalFreightCost DECIMAL(18,2) NOT NULL,

FOREIGN KEY (SellerKey)
REFERENCES dw.DimSeller(SellerKey),

FOREIGN KEY (OrderKey)
REFERENCES dw.FactOrders(OrderKey),

FOREIGN KEY (ProductKey)
REFERENCES dw.DimProduct(ProductKey)
);

CREATE TABLE dw.FactReviews (
ReviewKey INT IDENTITY(1,1) PRIMARY KEY,
ReviewId NVARCHAR(50) NOT NULL,
OrderKey INT NOT NULL,
SentDateKey INT NOT NULL,
AnsweredDateKey INT,
Rating INT,

FOREIGN KEY (OrderKey)
REFERENCES dw.FactOrders(OrderKey),

FOREIGN KEY (SentDateKey)
REFERENCES dw.DimDate(DateKey),

FOREIGN KEY (AnsweredDateKey)
REFERENCES dw.DimDate(DateKey)
);

CREATE TABLE dw.FactPayments (
PaymentKey INT IDENTITY(1,1) PRIMARY KEY,
OrderKey INT NOT NULL,
PaymentSequential INT NOT NULL,
PaymentMethod VARCHAR(50) NOT NULL,
Installments INT NOT NULL,
PaymentValue DECIMAL(18,2) NOT NULL
);
