USE RetailDW;
GO

IF SCHEMA_ID('mart') IS NULL
BEGIN
    EXEC('CREATE SCHEMA mart');
END;
GO

-- DimDate
CREATE OR ALTER VIEW mart.vw_DimDate
AS

SELECT
    DateKey,
    FullDate,

    [Year] AS CalendarYear,

    DATEPART(QUARTER, FullDate) AS QuarterNumber,

    [Month] AS MonthNumber,

    DATENAME(MONTH, FullDate) AS MonthName,

    [Day] AS DayOfMonth,

    DATENAME(WEEKDAY, FullDate) AS DayName

FROM dw.DimDate;
GO

-- DimProduct
CREATE OR ALTER VIEW mart.vw_DimProduct
AS

SELECT
    ProductKey,
    ProductId AS ProductID,
    Category AS ProductCategory

FROM dw.DimProduct;
GO

-- DimLocation
CREATE OR ALTER VIEW mart.vw_DimLocation
AS

WITH LocationRows AS
(
    -- Customer locations
    SELECT
        COALESCE(
            NULLIF(UPPER(LTRIM(RTRIM(ZipCodePrefix))), ''),
            'UNKNOWN'
        ) AS ZipCodePrefix,

        COALESCE(
            NULLIF(UPPER(LTRIM(RTRIM(City))), ''),
            'UNKNOWN'
        ) AS City,

        COALESCE(
            NULLIF(UPPER(LTRIM(RTRIM(State))), ''),
            'UNKNOWN'
        ) AS State

    FROM dw.DimCustomer

    UNION

    -- Seller locations
    SELECT
        COALESCE(
            NULLIF(UPPER(LTRIM(RTRIM(ZipCode))), ''),
            'UNKNOWN'
        ),

        COALESCE(
            NULLIF(UPPER(LTRIM(RTRIM(City))), ''),
            'UNKNOWN'
        ),

        COALESCE(
            NULLIF(UPPER(LTRIM(RTRIM(State))), ''),
            'UNKNOWN'
        )

    FROM dw.DimSeller

    UNION

    -- Ensure an unknown location is available
    SELECT
        'UNKNOWN',
        'UNKNOWN',
        'UNKNOWN'
)

SELECT
    CAST(
        CONCAT(
            'ZIP=', ZipCodePrefix,
            '|CITY=', City,
            '|STATE=', State
        ) AS VARCHAR(200)
    ) AS LocationKey,

    ZipCodePrefix,
    City,
    State

FROM LocationRows;
GO

-- FactSales
CREATE OR ALTER VIEW mart.vw_FactSales
AS

SELECT
    oi.OrderItemKey AS FactSalesKey,

    fo.OrderId AS OrderID,

    dc.CustomerId AS CustomerID,

    ds.SellerId AS SellerID,

    oi.ProductKey,

    fo.PurchaseDateKey,

    CustomerLocation.LocationKey
        AS CustomerLocationKey,

    SellerLocation.LocationKey
        AS SellerLocationKey,

    oi.Quantity,

    oi.TotalPrice AS ProductSalesAmount,

    oi.TotalFreightCost AS FreightAmount

FROM dw.FactOrderItems AS oi

LEFT JOIN dw.FactOrders AS fo
    ON oi.OrderKey = fo.OrderKey

LEFT JOIN dw.DimCustomer AS dc
    ON fo.CustomerKey = dc.CustomerKey

LEFT JOIN dw.DimSeller AS ds
    ON oi.SellerKey = ds.SellerKey

LEFT JOIN mart.vw_DimLocation AS CustomerLocation
    ON CustomerLocation.ZipCodePrefix =
        COALESCE(
            NULLIF(UPPER(LTRIM(RTRIM(dc.ZipCodePrefix))), ''),
            'UNKNOWN'
        )
    AND CustomerLocation.City =
        COALESCE(
            NULLIF(UPPER(LTRIM(RTRIM(dc.City))), ''),
            'UNKNOWN'
        )
    AND CustomerLocation.State =
        COALESCE(
            NULLIF(UPPER(LTRIM(RTRIM(dc.State))), ''),
            'UNKNOWN'
        )

LEFT JOIN mart.vw_DimLocation AS SellerLocation
    ON SellerLocation.ZipCodePrefix =
        COALESCE(
            NULLIF(UPPER(LTRIM(RTRIM(ds.ZipCode))), ''),
            'UNKNOWN'
        )
    AND SellerLocation.City =
        COALESCE(
            NULLIF(UPPER(LTRIM(RTRIM(ds.City))), ''),
            'UNKNOWN'
        )
    AND SellerLocation.State =
        COALESCE(
            NULLIF(UPPER(LTRIM(RTRIM(ds.State))), ''),
            'UNKNOWN'
        );

GO

-- FactOrderPerformance
CREATE OR ALTER VIEW mart.vw_FactOrderPerformance
AS

SELECT
    o.OrderKey AS FactOrderPerformanceKey,

    o.OrderId AS OrderID,

    c.CustomerId AS CustomerID,

    o.PurchaseDateKey,

    o.PurchaseApprovalDateKey,

    o.HandedDeliveryServiceDateKey,

    o.DeliveredDateKey,

    o.EstimatedDeliveryDateKey,

    Location.LocationKey AS CustomerLocationKey,

    o.Status,

    -- Delivery delay in days
    CASE
        WHEN DeliveredDate.FullDate IS NULL
          OR EstimatedDate.FullDate IS NULL
        THEN NULL

        ELSE DATEDIFF(
            DAY,
            EstimatedDate.FullDate,
            DeliveredDate.FullDate
        )
    END AS DelayDays,

    -- On-time delivery indicator
    CASE
        WHEN DeliveredDate.FullDate IS NULL
          OR EstimatedDate.FullDate IS NULL
        THEN NULL

        WHEN DeliveredDate.FullDate <= EstimatedDate.FullDate
        THEN 1

        ELSE 0
    END AS OnTimeIndicator

FROM dw.FactOrders AS o

LEFT JOIN dw.DimCustomer AS c
    ON o.CustomerKey = c.CustomerKey

LEFT JOIN mart.vw_DimLocation AS Location
    ON Location.ZipCodePrefix =
        COALESCE(
            NULLIF(UPPER(LTRIM(RTRIM(c.ZipCodePrefix))), ''),
            'UNKNOWN'
        )
    AND Location.City =
        COALESCE(
            NULLIF(UPPER(LTRIM(RTRIM(c.City))), ''),
            'UNKNOWN'
        )
    AND Location.State =
        COALESCE(
            NULLIF(UPPER(LTRIM(RTRIM(c.State))), ''),
            'UNKNOWN'
        )

LEFT JOIN mart.vw_DimDate AS DeliveredDate
    ON o.DeliveredDateKey = DeliveredDate.DateKey

LEFT JOIN mart.vw_DimDate AS EstimatedDate
    ON o.EstimatedDeliveryDateKey = EstimatedDate.DateKey;

GO

-- FactPaymentPerformance
CREATE OR ALTER VIEW mart.vw_FactPaymentPerformance
AS

SELECT
    p.PaymentKey AS FactPaymentPerformanceKey,

    o.OrderId AS OrderID,

    c.CustomerId AS CustomerID,

    Location.LocationKey AS CustomerLocationKey,

    o.PurchaseDateKey AS OrderPurchaseDateKey,

    p.PaymentSequential,

    p.PaymentMethod,

    p.Installments,

    p.PaymentValue

FROM dw.FactPayments AS p

LEFT JOIN dw.FactOrders AS o
    ON p.OrderKey = o.OrderKey

LEFT JOIN dw.DimCustomer AS c
    ON o.CustomerKey = c.CustomerKey

LEFT JOIN mart.vw_DimLocation AS Location
    ON Location.ZipCodePrefix =
        COALESCE(
            NULLIF(UPPER(LTRIM(RTRIM(c.ZipCodePrefix))), ''),
            'UNKNOWN'
        )
    AND Location.City =
        COALESCE(
            NULLIF(UPPER(LTRIM(RTRIM(c.City))), ''),
            'UNKNOWN'
        )
    AND Location.State =
        COALESCE(
            NULLIF(UPPER(LTRIM(RTRIM(c.State))), ''),
            'UNKNOWN'
        );

GO

-- FactReviewPerformance
CREATE OR ALTER VIEW mart.vw_FactReviewPerformance
AS

SELECT
    r.ReviewKey AS FactReviewPerformanceKey,

    r.ReviewId AS ReviewID,

    o.OrderId AS OrderID,

    c.CustomerId AS CustomerID,

    Location.LocationKey AS CustomerLocationKey,

    r.SentDateKey AS ReviewSentDateKey,

    r.AnsweredDateKey AS ReviewAnsweredDateKey,

    r.Rating AS ReviewScore,

    -- Time taken to answer the review
    CASE
        WHEN SentDate.FullDate IS NULL
          OR AnsweredDate.FullDate IS NULL
        THEN NULL

        ELSE DATEDIFF(
            DAY,
            SentDate.FullDate,
            AnsweredDate.FullDate
        )
    END AS ReviewResponseDays

FROM dw.FactReviews AS r

LEFT JOIN dw.FactOrders AS o
    ON r.OrderKey = o.OrderKey

LEFT JOIN dw.DimCustomer AS c
    ON o.CustomerKey = c.CustomerKey

LEFT JOIN mart.vw_DimLocation AS Location
    ON Location.ZipCodePrefix =
        COALESCE(
            NULLIF(UPPER(LTRIM(RTRIM(c.ZipCodePrefix))), ''),
            'UNKNOWN'
        )
    AND Location.City =
        COALESCE(
            NULLIF(UPPER(LTRIM(RTRIM(c.City))), ''),
            'UNKNOWN'
        )
    AND Location.State =
        COALESCE(
            NULLIF(UPPER(LTRIM(RTRIM(c.State))), ''),
            'UNKNOWN'
        )

LEFT JOIN mart.vw_DimDate AS SentDate
    ON r.SentDateKey = SentDate.DateKey

LEFT JOIN mart.vw_DimDate AS AnsweredDate
    ON r.AnsweredDateKey = AnsweredDate.DateKey;

GO

-- Verify all views created
SELECT
    TABLE_SCHEMA,
    TABLE_NAME,
    TABLE_TYPE
FROM INFORMATION_SCHEMA.TABLES
WHERE
    TABLE_SCHEMA = 'mart'
    AND TABLE_TYPE = 'VIEW'
ORDER BY TABLE_NAME;

-- Validate the data mart
 -- Compare source and mart row counts
 SELECT
    'FactSales' AS MartObject,

    (SELECT COUNT_BIG(*)
     FROM dw.FactOrderItems) AS SourceRows,

    (SELECT COUNT_BIG(*)
     FROM mart.vw_FactSales) AS MartRows

UNION ALL

SELECT
    'FactOrderPerformance',

    (SELECT COUNT_BIG(*)
     FROM dw.FactOrders),

    (SELECT COUNT_BIG(*)
     FROM mart.vw_FactOrderPerformance)

UNION ALL

SELECT
    'FactPaymentPerformance',

    (SELECT COUNT_BIG(*)
     FROM dw.FactPayments),

    (SELECT COUNT_BIG(*)
     FROM mart.vw_FactPaymentPerformance)

UNION ALL

SELECT
    'FactReviewPerformance',

    (SELECT COUNT_BIG(*)
     FROM dw.FactReviews),

    (SELECT COUNT_BIG(*)
     FROM mart.vw_FactReviewPerformance);

-- Compare financial totals
SELECT
    'Product Sales' AS Measure,

    (SELECT SUM(TotalPrice)
     FROM dw.FactOrderItems) AS WarehouseTotal,

    (SELECT SUM(ProductSalesAmount)
     FROM mart.vw_FactSales) AS MartTotal

UNION ALL

SELECT
    'Freight Amount',

    (SELECT SUM(TotalFreightCost)
     FROM dw.FactOrderItems),

    (SELECT SUM(FreightAmount)
     FROM mart.vw_FactSales)

UNION ALL

SELECT
    'Payment Value',

    (SELECT SUM(PaymentValue)
     FROM dw.FactPayments),

    (SELECT SUM(PaymentValue)
     FROM mart.vw_FactPaymentPerformance);

-- Check duplicate fact identifiers
-- Sales
SELECT
    FactSalesKey,
    COUNT(*) AS DuplicateCount
FROM mart.vw_FactSales
GROUP BY FactSalesKey
HAVING COUNT(*) > 1;

-- Order Performance
SELECT
    FactOrderPerformanceKey,
    COUNT(*) AS DuplicateCount
FROM mart.vw_FactOrderPerformance
GROUP BY FactOrderPerformanceKey
HAVING COUNT(*) > 1;

-- Payments
SELECT
    FactPaymentPerformanceKey,
    COUNT(*) AS DuplicateCount
FROM mart.vw_FactPaymentPerformance
GROUP BY FactPaymentPerformanceKey
HAVING COUNT(*) > 1;

-- Reviews
SELECT
    FactReviewPerformanceKey,
    COUNT(*) AS DuplicateCount
FROM mart.vw_FactReviewPerformance
GROUP BY FactReviewPerformanceKey
HAVING COUNT(*) > 1;

-- Check location key uniqueness
SELECT
    LocationKey,
    COUNT(*) AS DuplicateCount

FROM mart.vw_DimLocation

GROUP BY LocationKey

HAVING COUNT(*) > 1;

-- Check unmatched payment records
SELECT
    COUNT_BIG(*) AS UnmatchedPaymentRows

FROM dw.FactPayments AS p

LEFT JOIN dw.FactOrders AS o
    ON p.OrderKey = o.OrderKey

WHERE o.OrderKey IS NULL;


USE RetailDW;
GO

CREATE OR ALTER VIEW mart.vw_DimLocation
AS

WITH LocationRows AS
(
    -- Customer locations
    SELECT
        COALESCE(
            NULLIF(UPPER(LTRIM(RTRIM(ZipCodePrefix))), ''),
            'UNKNOWN'
        ) AS ZipCodePrefix,

        COALESCE(
            NULLIF(UPPER(LTRIM(RTRIM(City))), ''),
            'UNKNOWN'
        ) AS City,

        COALESCE(
            NULLIF(UPPER(LTRIM(RTRIM(State))), ''),
            'UNKNOWN'
        ) AS State

    FROM dw.DimCustomer

    UNION

    -- Seller locations
    SELECT
        COALESCE(
            NULLIF(UPPER(LTRIM(RTRIM(ZipCode))), ''),
            'UNKNOWN'
        ),

        COALESCE(
            NULLIF(UPPER(LTRIM(RTRIM(City))), ''),
            'UNKNOWN'
        ),

        COALESCE(
            NULLIF(UPPER(LTRIM(RTRIM(State))), ''),
            'UNKNOWN'
        )

    FROM dw.DimSeller

    UNION

    -- Unknown location
    SELECT
        'UNKNOWN',
        'UNKNOWN',
        'UNKNOWN'
)

SELECT
    CAST(
        DENSE_RANK() OVER (
            ORDER BY
                ZipCodePrefix,
                City,
                State
        ) AS INT
    ) AS LocationKey,

    ZipCodePrefix,
    City,
    State

FROM LocationRows;
GO

EXEC sys.sp_refreshview 'mart.vw_FactSales';
EXEC sys.sp_refreshview 'mart.vw_FactOrderPerformance';
EXEC sys.sp_refreshview 'mart.vw_FactPaymentPerformance';
EXEC sys.sp_refreshview 'mart.vw_FactReviewPerformance';
GO

SELECT TOP 20 *
FROM mart.vw_DimLocation;

SELECT *
FROM dw.DimProduct;