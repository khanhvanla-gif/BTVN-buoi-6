---thong ke va chuan hoa--
SELECT TOP 10 *,
	(YearlyIncome - (SELECT Min(YearlyIncome) FROM DimCustomer))/(SELECT Max(YearlyIncome) - Min(YearlyIncome) FROM DimCustomer) AS 'Min-Max Normalization'
FROM DimCustomer AS Table1
ORDER BY 'Min-Max Normalization' DESC

--join va cac bai tap tong hop---
--bt1--
SELECT DISTINCT
	FRS.SalesOrderNumber,
	DS.ResellerKey,
	DP.EnglishPromotionName
FROM FactResellerSales AS FRS
JOIN DimReseller AS DS
ON FRS.ResellerKey = DS.ResellerKey
JOIN DimPromotion AS DP
ON FRS.PromotionKey = DP.PromotionKey

--bt2--
SELECT 
	FIS.SalesOrderNumber,
	FIS.SalesOrderLineNumber,
	FIS.ProductKey,
	FIS.OrderQuantity,
	DP.Color,
	DP.Size,
	DP.ListPrice,
	CONCAT_WS(' ', DC.FirstName, DC.MiddleName, DC.LastName) AS 'Full Customer Name',
	DC.AddressLine1,
	DC.Gender
FROM FactInternetSales AS FIS
JOIN DimProduct AS DP
ON FIS.ProductKey = DP.ProductKey
JOIN DimCustomer AS DC
ON FIS.CustomerKey = DC.CustomerKey

--bt3--
SELECT
	DP.Color,
	SUM(FIS.OrderQuantity) AS 'Total Order Quantity'
FROM DimProduct AS DP
JOIN FactInternetSales AS FIS
ON DP.ProductKey = FIS.ProductKey
GROUP BY DP.Color

--bt4--
SELECT 
	DP.Size,
	AVG(FIS.OrderQuantity) AS 'Average Order Quantity'
FROM FactInternetSales AS FIS
JOIN DimProduct AS DP
ON FIS.ProductKey = DP.ProductKey
JOIN DimCustomer AS DC
ON FIS.CustomerKey = DC.CustomerKey
WHERE DC.BirthDate > '12-12-1980'
GROUP BY DP.Size

--bt5--
SELECT
	DST.SalesTerritoryCountry,
	YEAR(FRS.OrderDate) AS 'Year',
	SUM(FRS.SalesAmount) AS 'Total Revenue',
	(0.1*SUM(FRS.SalesAmount)) AS 'Bonus'
FROM DimSalesTerritory AS DST
JOIN FactResellerSales AS FRS
ON DST.SalesTerritoryKey = FRS.SalesTerritoryKey
GROUP BY DST.SalesTerritoryCountry, YEAR(FRS.OrderDate)

--bt6 va bt7--
SELECT 
	FIS.SalesOrderNumber,
	FIS.SalesOrderLineNumber,
	FIS.CustomerKey,
	FIS.ProductKey,
	FIS.OrderQuantity,
CASE
	WHEN DP.Color IN ('Black', 'Blue', 'Grey', 'Red') THEN 'DarkColor'
	WHEN DP.Color IN ('Silver', 'Silver/Black', 'White', 'Yellow') THEN 'BrightColor'
END AS ColorCategory
FROM FactInternetSales AS FIS
JOIN DimCustomer AS DC
ON FIS.CustomerKey = DC.CustomerKey
JOIN DimProduct AS DP
ON FIS.ProductKey = DP.ProductKey
WHERE YEAR(FIS.OrderDate) = 2011 AND YEAR(DC.BirthDate) > 1980 AND DC.Gender = 'F'
ORDER BY ColorCategory