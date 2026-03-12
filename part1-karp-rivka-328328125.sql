use [karp-rivka-328328125]
go
--1
;WITH TotalPerInvoice AS (
    SELECT DocNum, SUM(LineSum) AS TotalBeforeDiscount
    FROM SalesLine
    GROUP BY DocNum)

SELECT SUM(sl.Qty) AS TotalQty,
	   COUNT(DISTINCT sl.DocNum) AS InvoiceCount,
	   SUM(sl.LineSum - (sl.LineSum / CAST(it.TotalBeforeDiscount AS FLOAT)) * sh.DocDiscount) AS TotalNetSales
FROM SalesLine sl
	JOIN SalesHeader sh ON sl.DocNum = sh.DocNum
	JOIN TotalPerInvoice it ON sl.DocNum = it.DocNum
GROUP BY sl.ItemCode

--2
SELECT sl.DocNum
FROM SalesLine sl
WHERE sl.ItemCode IN ('3611010', '3611600')
GROUP BY sl.DocNum
HAVING COUNT(DISTINCT sl.ItemCode) = 2;

--3
;WITH TotalCatalogItems AS (SELECT COUNT(*) AS TotalCount FROM Items)

,SalesPersonDiversity AS(
	SELECT sh.SalesPersonCode, COUNT(DISTINCT sl.ItemCode) uniq
    FROM SalesHeader sh
    JOIN SalesLine sl ON sh.DocNum = sl.DocNum
    GROUP BY sh.SalesPersonCode)

SELECT SalesPersonName
FROM SalesPersonDiversity sd
JOIN SalesPerson sp ON sd.SalesPersonCode = sp.SalesPersonCode
WHERE sd.uniq = (SELECT TotalCount FROM TotalCatalogItems)

--4
;WITH SalesPersonPerformance AS (
    SELECT 
        sh.SalesPersonCode,
        COUNT(DISTINCT sl.ItemCode) AS Diversity,
        SUM(sl.Qty) AS TotalQty
    FROM SalesHeader sh
    JOIN SalesLine sl ON sh.DocNum = sl.DocNum
    GROUP BY sh.SalesPersonCode
),

MaxDiversityItems AS (
    SELECT DISTINCT sl.ItemCode
    FROM SalesLine sl
    JOIN SalesHeader sh ON sl.DocNum = sh.DocNum
    WHERE sh.SalesPersonCode = (SELECT TOP 1 SalesPersonCode FROM SalesPersonPerformance ORDER BY Diversity DESC)
),

MaxQtyItems AS (
    SELECT DISTINCT sl.ItemCode
    FROM SalesLine sl
    JOIN SalesHeader sh ON sl.DocNum = sh.DocNum
    WHERE sh.SalesPersonCode = (SELECT TOP 1 SalesPersonCode FROM SalesPersonPerformance ORDER BY TotalQty DESC)
),


MinDiversityItems AS (
    SELECT DISTINCT sl.ItemCode
    FROM SalesLine sl
    JOIN SalesHeader sh ON sl.DocNum = sh.DocNum
    WHERE sh.SalesPersonCode = (SELECT TOP 1 SalesPersonCode FROM SalesPersonPerformance ORDER BY Diversity ASC)
)

SELECT ItemCode FROM MaxDiversityItems
INTERSECT
SELECT ItemCode FROM MaxQtyItems
EXCEPT
SELECT ItemCode FROM MinDiversityItems

--5
;WITH SalesDetails AS (
    SELECT sh.SalesPersonCode,
           sl.ItemCode,
           sl.LineSum,
           AVG(sl.LineSum) OVER(PARTITION BY sh.SalesPersonCode) AS AvgSalesPerPerson
    FROM SalesHeader sh
    JOIN SalesLine sl ON sh.DocNum = sl.DocNum
)
SELECT SalesPersonCode,
       ItemCode,
       AvgSalesPerPerson AS AveragePerSalesPerson,
       SUM(LineSum) AS TotalItemSales
FROM SalesDetails
WHERE LineSum < AvgSalesPerPerson
GROUP BY SalesPersonCode, ItemCode, AvgSalesPerPerson

--6
;WITH PersonTotalQty AS (
    SELECT sh.SalesPersonCode, SUM(sl.Qty) AS TotalQty
    FROM SalesHeader sh
    JOIN SalesLine sl ON sh.DocNum = sl.DocNum
    GROUP BY sh.SalesPersonCode
),
RunningPercentage AS (
    SELECT SalesPersonCode, TotalQty,
           SUM(TotalQty) OVER(ORDER BY TotalQty DESC) * 1.0 / SUM(TotalQty) OVER() AS CumulativePct
    FROM PersonTotalQty
)
SELECT rp.SalesPersonCode, sh.DocNum, sl.Qty, sh.DocDate
FROM RunningPercentage rp
JOIN SalesHeader sh ON rp.SalesPersonCode = sh.SalesPersonCode
JOIN SalesLine sl ON sh.DocNum = sl.DocNum
WHERE rp.CumulativePct <= 0.88 OR (rp.CumulativePct - (rp.TotalQty * 1.0 / SUM(rp.TotalQty) OVER())) <= 0.88
ORDER BY rp.TotalQty DESC, sh.DocDate ASC

--7
SELECT sp.SalesPersonCode,
       (SELECT SUM(sl.LineSum) 
        FROM SalesLine sl 
        JOIN SalesHeader sh ON sl.DocNum = sh.DocNum 
        WHERE sh.SalesPersonCode = sp.SalesPersonCode) AS TotalSales,
       (SELECT AVG(InvoiceTotal) 
        FROM (SELECT SUM(sl2.LineSum) AS InvoiceTotal 
              FROM SalesLine sl2 
              JOIN SalesHeader sh2 ON sl2.DocNum = sh2.DocNum 
              WHERE sh2.SalesPersonCode = sp.SalesPersonCode 
              GROUP BY sl2.DocNum) AS SubTable) AS AvgSalesPerInvoice
FROM SalesPerson sp;
