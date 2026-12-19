-- Select the database
USE RetailDW;
GO

-- Create staging schema
CREATE SCHEMA stg;
GO

-- Create tables
CREATE TABLE stg.Customers (
CustomerId VARCHAR(50),
CustomerUniqueId VARCHAR(50),
CustomerZipCodePrefix VARCHAR(50),
CustomerCity VARCHAR(50),
CustomerState VARCHAR(50)
);

CREATE TABLE stg.OrderItems (
OrderId VARCHAR(50) NOT NULL,
OrderItemId TINYINT NOT NULL,
ProductId VARCHAR(50) NOT NULL,
SellerId VARCHAR(50) NOT NULL,
ShippingLimitDate VARCHAR(50),
Price DECIMAL(6,2),
FreightValue DECIMAL(6,2)
);

CREATE TABLE stg.Payments (
OrderId VARCHAR(50) NOT NULL,
PaymentSequential INT,
PaymentType VARCHAR(50),
PaymentInstallments INT,
PaymentValue DECIMAL(18,2)
);

CREATE TABLE stg.Reviews (
ReviewId NVARCHAR(50),
OrderId NVARCHAR(50),
ReviewScore NVARCHAR(10),
ReviewCommentTitle NVARCHAR(400),
ReviewCommentMessage NVARCHAR(500),
ReviewCreationDate NVARCHAR(50),
ReviewAnswerTimestamp NVARCHAR(50)
);

CREATE TABLE stg.Orders (
OrderId VARCHAR(50) NOT NULL,
CustomerId VARCHAR(50) NOT NULL,
OrderStatus VARCHAR(20),
OrderPurchaseTimestamp VARCHAR(50),
OrderApprovalAt VARCHAR(50),
OrderDeliveredCarrierDate VARCHAR(50),
OrderDeliveredCustomerDate VARCHAR(50),
OrderEstimatedDeliveryDate VARCHAR(50)
);

CREATE TABLE stg.Products (
ProductId VARCHAR(50),
ProductCategory VARCHAR(50),
ProductNameLength VARCHAR(50),
ProductDescriptionLength VARCHAR(50),
ProductPhotosQuantity VARCHAR(50),
ProductWeight_g VARCHAR(50),
ProductLength_cm VARCHAR(50),
ProductHeight_cm VARCHAR(50),
ProductWidth_cm VARCHAR(50)
);

CREATE TABLE stg.Sellers (
SellerId VARCHAR(50),
SellerZipCodePrefix VARCHAR(50),
SellerCity VARCHAR(50),
SellerState VARCHAR(10)
);

CREATE TABLE stg.ProductCategoryNames (
ProductCategoryName NVARCHAR(100),
ProductNameCategoryEnglish NVARCHAR(100)
);

-- Transformed data
CREATE TABLE stg.CustomersCleaned (
CustomerId VARCHAR(50) PRIMARY KEY,
CustomerUniqueId VARCHAR(50) NOT NULL,
CustomerZipCodePrefix VARCHAR(50),
CustomerCity VARCHAR(50),
CustomerState VARCHAR(50)
);

CREATE TABLE stg.OrderItemsCleaned (
OrderId VARCHAR(50) NOT NULL,
ProductId VARCHAR(50) NOT NULL,
SellerId VARCHAR(50) NOT NULL,
Quantity INT,
TotalPrice DECIMAL(18,2),
TotalFreightValue DECIMAL(18,2)
);

CREATE TABLE stg.ReviewsCleaned (
ReviewId NVARCHAR(50) NOT NULL,
OrderId NVARCHAR(50) NOT NULL,
ReviewScore INT,
ReviewCreationDate DATE,
ReviewAnswerTimestamp DATE
);

CREATE TABLE stg.OrdersCleaned (
OrderId VARCHAR(50) NOT NULL,
CustomerId VARCHAR(50) NOT NULL,
OrderStatus VARCHAR(20),
OrderPurchaseTimestamp DATE,
OrderApprovalAt DATE,
OrderDeliveredCarrierDate DATE,
OrderDeliveredCustomerDate DATE,
OrderEstimatedDeliveryDate DATE
);

CREATE TABLE stg.ProductsCleaned (
ProductId VARCHAR(50),
ProductCategory NVARCHAR(100),
ProductNameLength VARCHAR(50),
ProductDescriptionLength VARCHAR(50),
ProductPhotosQuantity VARCHAR(50),
ProductWeight_g VARCHAR(50),
ProductLength_cm VARCHAR(50),
ProductHeight_cm VARCHAR(50),
ProductWidth_cm VARCHAR(50)
);

CREATE TABLE stg.PaymentsCleaned (
OrderId VARCHAR(50) NOT NULL,
PaymentSequential INT,
PaymentType VARCHAR(50),
PaymentInstallments INT,
PaymentValue DECIMAL(18,2)
);

CREATE TABLE stg.SellersCleaned (
SellerId VARCHAR(50) NOT NULL,
SellerZipCodePrefix VARCHAR(50),
SellerCity VARCHAR(50),
SellerState VARCHAR(50)
);

CREATE TABLE stg.UniqueCustomers (
CustomerUniqueId VARCHAR(50) PRIMARY KEY,
CustomerZipCodePrefix SMALLINT,
CustomerCity VARCHAR(50),
CustomerState VARCHAR(50)
);

CREATE TABLE stg.OrdertoSellerMapping (
OrderId VARCHAR(50),
SellerId VARCHAR(100)
);
