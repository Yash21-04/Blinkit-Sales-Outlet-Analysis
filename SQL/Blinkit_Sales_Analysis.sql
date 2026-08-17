/*

BLINKIT SALES & OUTLET PERFORMANCE ANALYSIS

Tools:
- MySQL
- Power BI

Objective:
Analyze Blinkit sales, product performance, customer ratings,
item visibility, and outlet performance to identify useful
business trends and opportunities.

Analysis Areas:
1. Data Profiling & Quality Checks
2. Data Cleaning
3. Executive KPIs
4. Product Performance
5. Product Mix
6. Outlet Performance
7. Advanced Business Analysis

*/


/* 
   1. DATABASE SETUP
*/
USE blinkitdb;

/* 
   2. DATA PROFILING & QUALITY CHECKS
*/

-- Check table structure
DESCRIBE blinkit_data;


-- Total number of records
SELECT
    COUNT(*) AS Total_Records
FROM blinkit_data;


-- Check for missing values
SELECT
    COUNT(*) AS Total_Records,

    SUM(CASE WHEN `Item Identifier` IS NULL
        THEN 1 ELSE 0 END) AS Missing_Item_Identifier,

    SUM(CASE WHEN `Item Weight` IS NULL
        THEN 1 ELSE 0 END) AS Missing_Item_Weight,

    SUM(CASE WHEN `Item_Fat_Content` IS NULL
        THEN 1 ELSE 0 END) AS Missing_Fat_Content,

    SUM(CASE WHEN `Item Visibility` IS NULL
        THEN 1 ELSE 0 END) AS Missing_Item_Visibility,

    SUM(CASE WHEN `Item Type` IS NULL
        THEN 1 ELSE 0 END) AS Missing_Item_Type,

    SUM(CASE WHEN `Total Sales` IS NULL
        THEN 1 ELSE 0 END) AS Missing_Total_Sales,

    SUM(CASE WHEN `Rating` IS NULL
        THEN 1 ELSE 0 END) AS Missing_Rating,

    SUM(CASE WHEN `Outlet_Establishment_Year` IS NULL
        THEN 1 ELSE 0 END) AS Missing_Establishment_Year,

    SUM(CASE WHEN `Outlet Size` IS NULL
        THEN 1 ELSE 0 END) AS Missing_Outlet_Size,

    SUM(CASE WHEN `Outlet Location Type` IS NULL
        THEN 1 ELSE 0 END) AS Missing_Location_Type,

    SUM(CASE WHEN `Outlet Type` IS NULL
        THEN 1 ELSE 0 END) AS Missing_Outlet_Type

FROM blinkit_data;


-- Check distinct fat-content values
SELECT DISTINCT
    `Item_Fat_Content`
FROM blinkit_data;


-- Check distinct outlet sizes
SELECT DISTINCT
    `Outlet Size`
FROM blinkit_data;


-- Check distinct outlet location types
SELECT DISTINCT
    `Outlet Location Type`
FROM blinkit_data;


-- Check distinct outlet types
SELECT DISTINCT
    `Outlet Type`
FROM blinkit_data;


-- Check distinct item categories
SELECT DISTINCT
    `Item Type`
FROM blinkit_data;


-- Check numerical ranges
SELECT
    MIN(`Total Sales`) AS Min_Sales,
    MAX(`Total Sales`) AS Max_Sales,
    MIN(`Rating`) AS Min_Rating,
    MAX(`Rating`) AS Max_Rating,
    MIN(`Item Visibility`) AS Min_Visibility,
    MAX(`Item Visibility`) AS Max_Visibility
FROM blinkit_data;


-- Check repeated item-outlet combinations
SELECT
    `Item Identifier`,
    `Outlet Identifier`,
    COUNT(*) AS Record_Count
FROM blinkit_data
GROUP BY
    `Item Identifier`,
    `Outlet Identifier`
HAVING COUNT(*) > 1;


-- Check fat-content distribution
SELECT
    `Item_Fat_Content`,
    COUNT(*) AS Record_Count
FROM blinkit_data
GROUP BY `Item_Fat_Content`
ORDER BY Record_Count DESC;


-- Check for unwanted spaces in Item Type

SELECT DISTINCT
    `Item Type`
FROM blinkit_data
WHERE `Item Type` <> TRIM(`Item Type`);


-- Check for unwanted spaces in Outlet Type
SELECT DISTINCT
    `Outlet Type`
FROM blinkit_data
WHERE `Outlet Type` <> TRIM(`Outlet Type`);


-- Check for unwanted spaces in Outlet Size
SELECT DISTINCT
    `Outlet Size`
FROM blinkit_data
WHERE `Outlet Size` <> TRIM(`Outlet Size`);


-- Check outlet-size distribution
SELECT
    `Outlet Size`,
    COUNT(*) AS Record_Count
FROM blinkit_data
GROUP BY `Outlet Size`
ORDER BY Record_Count DESC;


-- Check invalid ratings
SELECT
    COUNT(*) AS Invalid_Ratings
FROM blinkit_data
WHERE `Rating` < 0
   OR `Rating` > 5;


-- Rating distribution
SELECT
    `Rating`,
    COUNT(*) AS Record_Count
FROM blinkit_data
GROUP BY `Rating`
ORDER BY `Rating`;


-- Check invalid visibility values
SELECT
    COUNT(*) AS Invalid_Visibility
FROM blinkit_data
WHERE `Item Visibility` < 0;


-- Visibility range
SELECT
    MIN(`Item Visibility`) AS Min_Visibility,
    MAX(`Item Visibility`) AS Max_Visibility
FROM blinkit_data;


-- Check invalid sales values
SELECT
    COUNT(*) AS Invalid_Sales
FROM blinkit_data
WHERE `Total Sales` < 0;


-- Sales range
SELECT
    MIN(`Total Sales`) AS Min_Sales,
    MAX(`Total Sales`) AS Max_Sales
FROM blinkit_data;


-- Establishment year range
SELECT
    MIN(`Outlet_Establishment_Year`) AS Earliest_Year,
    MAX(`Outlet_Establishment_Year`) AS Latest_Year
FROM blinkit_data;


-- Establishment year distribution
SELECT
    `Outlet_Establishment_Year`,
    COUNT(*) AS Record_Count
FROM blinkit_data
GROUP BY `Outlet_Establishment_Year`
ORDER BY `Outlet_Establishment_Year`;


/*
   3. DATA CLEANING
*/

-- Standardize inconsistent fat-content values
UPDATE blinkit_data
SET `Item_Fat_Content` =
    CASE
        WHEN LOWER(TRIM(`Item_Fat_Content`))
             IN ('lf', 'low fat')
            THEN 'Low Fat'

        WHEN LOWER(TRIM(`Item_Fat_Content`))
             IN ('reg', 'regular')
            THEN 'Regular'

        ELSE TRIM(`Item_Fat_Content`)
    END;


-- Validate the cleaned values
SELECT DISTINCT
    `Item_Fat_Content`
FROM blinkit_data
ORDER BY `Item_Fat_Content`;


/*
   4. EXECUTIVE KPIs
*/

-- Overall business performance

SELECT
    CAST(
        SUM(`Total Sales`)
        AS DECIMAL(12,2)
    ) AS Total_Sales,

    COUNT(*) AS Total_Records,

    COUNT(DISTINCT `Item Identifier`) AS Unique_Items,

    CAST(
        AVG(`Total Sales`)
        AS DECIMAL(10,2)
    ) AS Avg_Sales_Per_Record,

    CAST(
        AVG(`Rating`)
        AS DECIMAL(10,2)
    ) AS Avg_Rating,

    COUNT(DISTINCT `Outlet Identifier`) AS No_Of_Outlets,

    CAST(
        SUM(`Total Sales`) /
        COUNT(DISTINCT `Outlet Identifier`)
        AS DECIMAL(12,2)
    ) AS Sales_Per_Outlet,

    CAST(
        SUM(
            CASE
                WHEN `Item_Fat_Content` = 'Low Fat'
                THEN `Total Sales`
                ELSE 0
            END
        ) * 100.0 /
        SUM(`Total Sales`)
        AS DECIMAL(10,2)
    ) AS Low_Fat_Sales_Percentage,

    CAST(
        SUM(
            CASE
                WHEN `Item_Fat_Content` = 'Regular'
                THEN `Total Sales`
                ELSE 0
            END
        ) * 100.0 /
        SUM(`Total Sales`)
        AS DECIMAL(10,2)
    ) AS Regular_Sales_Percentage

FROM blinkit_data;


/*
   5. PRODUCT PERFORMANCE ANALYSIS
 */


-- 5.1 Product category performance

WITH ProductPerformance AS (
    SELECT
        `Item Type`,
        SUM(`Total Sales`) AS Total_Sales,
        AVG(`Total Sales`) AS Avg_Sales,
        AVG(`Rating`) AS Avg_Rating,
        AVG(`Item Visibility`) AS Avg_Visibility,
        COUNT(*) AS No_Of_Records
    FROM blinkit_data
    GROUP BY `Item Type`
)
SELECT
    `Item Type`,

    CAST(
        Total_Sales
        AS DECIMAL(12,2)
    ) AS Total_Sales,

    CAST(
        Avg_Sales
        AS DECIMAL(10,2)
    ) AS Avg_Sales,

    No_Of_Records,

    CAST(
        Avg_Rating
        AS DECIMAL(10,2)
    ) AS Avg_Rating,

    CAST(
        Avg_Visibility
        AS DECIMAL(10,4)
    ) AS Avg_Visibility

FROM ProductPerformance
ORDER BY Total_Sales DESC;


-- 5.2 Product sales contribution

WITH ProductSales AS (
    SELECT
        `Item Type`,
        SUM(`Total Sales`) AS Total_Sales
    FROM blinkit_data
    GROUP BY `Item Type`
)
SELECT
    `Item Type`,

    CAST(
        Total_Sales
        AS DECIMAL(12,2)
    ) AS Total_Sales,

    CAST(
        Total_Sales * 100.0 /
        SUM(Total_Sales) OVER()
        AS DECIMAL(10,2)
    ) AS Sales_Contribution_Percentage

FROM ProductSales
ORDER BY Total_Sales DESC;


-- 5.3 Top 5 product categories by sales

WITH ProductSales AS (
    SELECT
        `Item Type`,
        SUM(`Total Sales`) AS Total_Sales
    FROM blinkit_data
    GROUP BY `Item Type`
),
RankedProducts AS (
    SELECT
        `Item Type`,
        Total_Sales,

        DENSE_RANK() OVER (
            ORDER BY Total_Sales DESC
        ) AS Sales_Rank

    FROM ProductSales
)
SELECT
    Sales_Rank,
    `Item Type`,

    CAST(
        Total_Sales
        AS DECIMAL(12,2)
    ) AS Total_Sales,

    CAST(
        Total_Sales * 100.0 /
        SUM(Total_Sales) OVER()
        AS DECIMAL(10,2)
    ) AS Sales_Contribution_Percentage

FROM RankedProducts
WHERE Sales_Rank <= 5
ORDER BY Sales_Rank;


-- 5.4 Bottom 5 product categories by sales

WITH ProductSales AS (
    SELECT
        `Item Type`,
        SUM(`Total Sales`) AS Total_Sales
    FROM blinkit_data
    GROUP BY `Item Type`
),
RankedProducts AS (
    SELECT
        `Item Type`,
        Total_Sales,

        DENSE_RANK() OVER (
            ORDER BY Total_Sales ASC
        ) AS Sales_Rank

    FROM ProductSales
)
SELECT
    Sales_Rank,
    `Item Type`,

    CAST(
        Total_Sales
        AS DECIMAL(12,2)
    ) AS Total_Sales

FROM RankedProducts
WHERE Sales_Rank <= 5
ORDER BY Sales_Rank;


-- 5.5 Top 5 rated product categories

WITH ProductRatings AS (
    SELECT
        `Item Type`,
        AVG(`Rating`) AS Avg_Rating,
        SUM(`Total Sales`) AS Total_Sales
    FROM blinkit_data
    GROUP BY `Item Type`
),
RankedProducts AS (
    SELECT
        `Item Type`,
        Avg_Rating,
        Total_Sales,

        DENSE_RANK() OVER (
            ORDER BY Avg_Rating DESC
        ) AS Rating_Rank

    FROM ProductRatings
)
SELECT
    Rating_Rank,
    `Item Type`,

    CAST(
        Avg_Rating
        AS DECIMAL(10,2)
    ) AS Avg_Rating,

    CAST(
        Total_Sales
        AS DECIMAL(12,2)
    ) AS Total_Sales

FROM RankedProducts
WHERE Rating_Rank <= 5
ORDER BY Rating_Rank;


/* 
   6. PRODUCT MIX ANALYSIS
*/


-- 6.1 Overall fat-content performance

SELECT
    `Item_Fat_Content`,

    CAST(
        SUM(`Total Sales`)
        AS DECIMAL(12,2)
    ) AS Total_Sales,

    COUNT(*) AS No_Of_Records,

    CAST(
        AVG(`Total Sales`)
        AS DECIMAL(10,2)
    ) AS Avg_Sales,

    CAST(
        AVG(`Rating`)
        AS DECIMAL(10,2)
    ) AS Avg_Rating,

    CAST(
        SUM(`Total Sales`) * 100.0 /
        SUM(SUM(`Total Sales`)) OVER()
        AS DECIMAL(10,2)
    ) AS Sales_Contribution_Percentage

FROM blinkit_data
GROUP BY `Item_Fat_Content`
ORDER BY Total_Sales DESC;


-- 6.2 Fat-content performance by outlet location

SELECT
    `Outlet Location Type`,
    `Item_Fat_Content`,

    CAST(
        SUM(`Total Sales`)
        AS DECIMAL(12,2)
    ) AS Total_Sales,

    COUNT(*) AS No_Of_Records,

    CAST(
        AVG(`Total Sales`)
        AS DECIMAL(10,2)
    ) AS Avg_Sales

FROM blinkit_data

GROUP BY
    `Outlet Location Type`,
    `Item_Fat_Content`

ORDER BY
    `Outlet Location Type`,
    Total_Sales DESC;


-- 6.3 Low Fat vs Regular sales difference

WITH FatSales AS (
    SELECT
        `Outlet Location Type`,

        SUM(
            CASE
                WHEN `Item_Fat_Content` = 'Low Fat'
                THEN `Total Sales`
                ELSE 0
            END
        ) AS Low_Fat_Sales,

        SUM(
            CASE
                WHEN `Item_Fat_Content` = 'Regular'
                THEN `Total Sales`
                ELSE 0
            END
        ) AS Regular_Sales

    FROM blinkit_data

    GROUP BY `Outlet Location Type`
)

SELECT
    `Outlet Location Type`,

    CAST(
        Low_Fat_Sales
        AS DECIMAL(12,2)
    ) AS Low_Fat_Sales,

    CAST(
        Regular_Sales
        AS DECIMAL(12,2)
    ) AS Regular_Sales,

    CAST(
        Low_Fat_Sales - Regular_Sales
        AS DECIMAL(12,2)
    ) AS Sales_Difference,

    CASE
        WHEN Low_Fat_Sales > Regular_Sales
            THEN 'Low Fat'

        WHEN Regular_Sales > Low_Fat_Sales
            THEN 'Regular'

        ELSE 'Equal'
    END AS Higher_Selling_Fat_Content

FROM FatSales
ORDER BY `Outlet Location Type`;


-- 6.4 Fat-content sales percentage by outlet location

SELECT
    `Outlet Location Type`,

    CAST(
        SUM(
            CASE
                WHEN `Item_Fat_Content` = 'Low Fat'
                THEN `Total Sales`
                ELSE 0
            END
        ) * 100.0 /
        SUM(`Total Sales`)
        AS DECIMAL(10,2)
    ) AS Low_Fat_Sales_Percentage,

    CAST(
        SUM(
            CASE
                WHEN `Item_Fat_Content` = 'Regular'
                THEN `Total Sales`
                ELSE 0
            END
        ) * 100.0 /
        SUM(`Total Sales`)
        AS DECIMAL(10,2)
    ) AS Regular_Sales_Percentage

FROM blinkit_data

GROUP BY `Outlet Location Type`

ORDER BY `Outlet Location Type`;


/*
   7. OUTLET PERFORMANCE ANALYSIS
*/


-- 7.1 Outlet type performance

WITH OutletPerformance AS (
    SELECT
        `Outlet Type`,

        COUNT(DISTINCT `Outlet Identifier`)
            AS No_Of_Outlets,

        SUM(`Total Sales`)
            AS Total_Sales,

        COUNT(*) AS No_Of_Records,

        AVG(`Total Sales`)
            AS Avg_Sales,

        AVG(`Rating`)
            AS Avg_Rating,

        AVG(`Item Visibility`)
            AS Avg_Visibility

    FROM blinkit_data

    GROUP BY `Outlet Type`
)

SELECT
    `Outlet Type`,
    No_Of_Outlets,

    CAST(
        Total_Sales
        AS DECIMAL(12,2)
    ) AS Total_Sales,

    No_Of_Records,

    CAST(
        Avg_Sales
        AS DECIMAL(10,2)
    ) AS Avg_Sales,

    CAST(
        Total_Sales / No_Of_Outlets
        AS DECIMAL(12,2)
    ) AS Sales_Per_Outlet,

    CAST(
        Avg_Rating
        AS DECIMAL(10,2)
    ) AS Avg_Rating,

    CAST(
        Avg_Visibility
        AS DECIMAL(10,4)
    ) AS Avg_Visibility

FROM OutletPerformance

ORDER BY Total_Sales DESC;


-- 7.2 Outlet location performance

WITH LocationPerformance AS (
    SELECT
        `Outlet Location Type`,

        COUNT(DISTINCT `Outlet Identifier`)
            AS No_Of_Outlets,

        SUM(`Total Sales`)
            AS Total_Sales,

        COUNT(*) AS No_Of_Records,

        AVG(`Rating`)
            AS Avg_Rating

    FROM blinkit_data

    GROUP BY `Outlet Location Type`
)

SELECT
    `Outlet Location Type`,
    No_Of_Outlets,

    CAST(
        Total_Sales
        AS DECIMAL(12,2)
    ) AS Total_Sales,

    No_Of_Records,

    CAST(
        Total_Sales / No_Of_Outlets
        AS DECIMAL(12,2)
    ) AS Sales_Per_Outlet,

    CAST(
        Avg_Rating
        AS DECIMAL(10,2)
    ) AS Avg_Rating,

    CAST(
        Total_Sales * 100.0 /
        SUM(Total_Sales) OVER()
        AS DECIMAL(10,2)
    ) AS Sales_Contribution_Percentage

FROM LocationPerformance

ORDER BY Total_Sales DESC;


-- 7.3 Outlet size performance

WITH SizePerformance AS (
    SELECT
        `Outlet Size`,

        COUNT(DISTINCT `Outlet Identifier`)
            AS No_Of_Outlets,

        SUM(`Total Sales`)
            AS Total_Sales,

        COUNT(*) AS No_Of_Records,

        AVG(`Rating`)
            AS Avg_Rating

    FROM blinkit_data

    GROUP BY `Outlet Size`
)

SELECT
    `Outlet Size`,
    No_Of_Outlets,

    CAST(
        Total_Sales
        AS DECIMAL(12,2)
    ) AS Total_Sales,

    No_Of_Records,

    CAST(
        Total_Sales / No_Of_Outlets
        AS DECIMAL(12,2)
    ) AS Sales_Per_Outlet,

    CAST(
        Avg_Rating
        AS DECIMAL(10,2)
    ) AS Avg_Rating,

    CAST(
        Total_Sales * 100.0 /
        SUM(Total_Sales) OVER()
        AS DECIMAL(10,2)
    ) AS Sales_Contribution_Percentage

FROM SizePerformance

ORDER BY Total_Sales DESC;


-- 7.4 Outlet performance by establishment year

SELECT
    `Outlet_Establishment_Year`,

    COUNT(DISTINCT `Outlet Identifier`)
        AS No_Of_Outlets,

    CAST(
        SUM(`Total Sales`)
        AS DECIMAL(12,2)
    ) AS Total_Sales,

    CAST(
        SUM(`Total Sales`) /
        COUNT(DISTINCT `Outlet Identifier`)
        AS DECIMAL(12,2)
    ) AS Sales_Per_Outlet,

    COUNT(*) AS No_Of_Records,

    CAST(
        AVG(`Rating`)
        AS DECIMAL(10,2)
    ) AS Avg_Rating

FROM blinkit_data

GROUP BY `Outlet_Establishment_Year`

ORDER BY `Outlet_Establishment_Year`;


-- 7.5 Outlet productivity ranking

WITH OutletPerformance AS (
    SELECT
        `Outlet Type`,

        COUNT(DISTINCT `Outlet Identifier`)
            AS No_Of_Outlets,

        SUM(`Total Sales`)
            AS Total_Sales

    FROM blinkit_data

    GROUP BY `Outlet Type`
),

RankedOutlets AS (
    SELECT
        `Outlet Type`,
        No_Of_Outlets,
        Total_Sales,

        Total_Sales / No_Of_Outlets
            AS Sales_Per_Outlet,

        DENSE_RANK() OVER (
            ORDER BY
                Total_Sales / No_Of_Outlets DESC
        ) AS Productivity_Rank

    FROM OutletPerformance
)

SELECT
    Productivity_Rank,
    `Outlet Type`,
    No_Of_Outlets,

    CAST(
        Total_Sales
        AS DECIMAL(12,2)
    ) AS Total_Sales,

    CAST(
        Sales_Per_Outlet
        AS DECIMAL(12,2)
    ) AS Sales_Per_Outlet

FROM RankedOutlets

ORDER BY Productivity_Rank;


-- 7.6 Outlet sales contribution

WITH OutletSales AS (
    SELECT
        `Outlet Type`,
        SUM(`Total Sales`) AS Total_Sales

    FROM blinkit_data

    GROUP BY `Outlet Type`
),

OutletContribution AS (
    SELECT
        `Outlet Type`,
        Total_Sales,

        Total_Sales * 100.0 /
        SUM(Total_Sales) OVER()
            AS Sales_Contribution_Percentage

    FROM OutletSales
)

SELECT
    `Outlet Type`,

    CAST(
        Total_Sales
        AS DECIMAL(12,2)
    ) AS Total_Sales,

    CAST(
        Sales_Contribution_Percentage
        AS DECIMAL(10,2)
    ) AS Sales_Contribution_Percentage,

    CAST(
        SUM(Sales_Contribution_Percentage)
        OVER (
            ORDER BY Total_Sales DESC
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        )
        AS DECIMAL(10,2)
    ) AS Cumulative_Sales_Percentage

FROM OutletContribution

ORDER BY Total_Sales DESC;


-- 7.7 Multi-metric outlet ranking

WITH OutletPerformance AS (
    SELECT
        `Outlet Type`,

        COUNT(DISTINCT `Outlet Identifier`)
            AS No_Of_Outlets,

        SUM(`Total Sales`)
            AS Total_Sales,

        AVG(`Rating`)
            AS Avg_Rating

    FROM blinkit_data

    GROUP BY `Outlet Type`
)

SELECT
    `Outlet Type`,
    No_Of_Outlets,

    CAST(
        Total_Sales
        AS DECIMAL(12,2)
    ) AS Total_Sales,

    CAST(
        Total_Sales / No_Of_Outlets
        AS DECIMAL(12,2)
    ) AS Sales_Per_Outlet,

    CAST(
        Avg_Rating
        AS DECIMAL(10,2)
    ) AS Avg_Rating,

    DENSE_RANK() OVER (
        ORDER BY Total_Sales DESC
    ) AS Sales_Rank,

    DENSE_RANK() OVER (
        ORDER BY Total_Sales / No_Of_Outlets DESC
    ) AS Productivity_Rank,

    DENSE_RANK() OVER (
        ORDER BY Avg_Rating DESC
    ) AS Rating_Rank

FROM OutletPerformance

ORDER BY Sales_Rank;


-- 7.8 Outlet performance classification

WITH OutletPerformance AS (
    SELECT
        `Outlet Type`,

        COUNT(DISTINCT `Outlet Identifier`)
            AS No_Of_Outlets,

        SUM(`Total Sales`)
            AS Total_Sales,

        AVG(`Rating`)
            AS Avg_Rating

    FROM blinkit_data

    GROUP BY `Outlet Type`
),

RankedOutlets AS (
    SELECT
        `Outlet Type`,
        No_Of_Outlets,
        Total_Sales,
        Avg_Rating,

        Total_Sales / No_Of_Outlets
            AS Sales_Per_Outlet,

        DENSE_RANK() OVER (
            ORDER BY Total_Sales DESC
        ) AS Sales_Rank,

        DENSE_RANK() OVER (
            ORDER BY Total_Sales / No_Of_Outlets DESC
        ) AS Productivity_Rank

    FROM OutletPerformance
)

SELECT
    `Outlet Type`,

    CAST(
        Total_Sales
        AS DECIMAL(12,2)
    ) AS Total_Sales,

    No_Of_Outlets,

    CAST(
        Sales_Per_Outlet
        AS DECIMAL(12,2)
    ) AS Sales_Per_Outlet,

    CAST(
        Avg_Rating
        AS DECIMAL(10,2)
    ) AS Avg_Rating,

    Sales_Rank,
    Productivity_Rank,

    CASE
        WHEN Sales_Rank = 1
             AND Productivity_Rank = 1
            THEN 'Top Overall Performer'

        WHEN Sales_Rank = 1
            THEN 'Highest Sales'

        WHEN Productivity_Rank = 1
            THEN 'Highest Productivity'

        ELSE 'Other'
    END AS Performance_Category

FROM RankedOutlets

ORDER BY Sales_Rank;


/*
   8. ADVANCED BUSINESS ANALYSIS
*/


-- 8.1 Product sales and rating segmentation

WITH ProductPerformance AS (
    SELECT
        `Item Type`,
        SUM(`Total Sales`) AS Total_Sales,
        AVG(`Rating`) AS Avg_Rating

    FROM blinkit_data

    GROUP BY `Item Type`
),

BenchmarkedProducts AS (
    SELECT
        `Item Type`,
        Total_Sales,
        Avg_Rating,

        AVG(Total_Sales) OVER()
            AS Avg_Category_Sales,

        AVG(Avg_Rating) OVER()
            AS Avg_Category_Rating

    FROM ProductPerformance
)

SELECT
    `Item Type`,

    CAST(
        Total_Sales
        AS DECIMAL(12,2)
    ) AS Total_Sales,

    CAST(
        Avg_Rating
        AS DECIMAL(10,2)
    ) AS Avg_Rating,

    CASE
        WHEN Total_Sales >= Avg_Category_Sales
             AND Avg_Rating < Avg_Category_Rating
            THEN 'High Sales - Low Rating'

        WHEN Total_Sales >= Avg_Category_Sales
             AND Avg_Rating >= Avg_Category_Rating
            THEN 'High Sales - High Rating'

        WHEN Total_Sales < Avg_Category_Sales
             AND Avg_Rating >= Avg_Category_Rating
            THEN 'Low Sales - High Rating'

        ELSE 'Low Sales - Low Rating'
    END AS Performance_Segment

FROM BenchmarkedProducts

ORDER BY Total_Sales DESC;


-- 8.2 Business-oriented product classification

WITH ProductPerformance AS (
    SELECT
        `Item Type`,
        SUM(`Total Sales`) AS Total_Sales,
        AVG(`Rating`) AS Avg_Rating

    FROM blinkit_data

    GROUP BY `Item Type`
),

Benchmarks AS (
    SELECT
        AVG(Total_Sales) AS Avg_Sales,
        AVG(Avg_Rating) AS Avg_Rating

    FROM ProductPerformance
)

SELECT
    P.`Item Type`,

    CAST(
        P.Total_Sales
        AS DECIMAL(12,2)
    ) AS Total_Sales,

    CAST(
        P.Avg_Rating
        AS DECIMAL(10,2)
    ) AS Avg_Rating,

    CASE
        WHEN P.Total_Sales < B.Avg_Sales
             AND P.Avg_Rating < B.Avg_Rating
            THEN 'Needs Immediate Attention'

        WHEN P.Total_Sales < B.Avg_Sales
             AND P.Avg_Rating >= B.Avg_Rating
            THEN 'Low Sales - Good Rating'

        WHEN P.Total_Sales >= B.Avg_Sales
             AND P.Avg_Rating < B.Avg_Rating
            THEN 'High Sales - Rating Opportunity'

        ELSE 'Strong Performer'
    END AS Business_Category

FROM ProductPerformance P

CROSS JOIN Benchmarks B

ORDER BY Total_Sales DESC;


-- 8.3 Cumulative product sales contribution

WITH ProductSales AS (
    SELECT
        `Item Type`,
        SUM(`Total Sales`) AS Total_Sales

    FROM blinkit_data

    GROUP BY `Item Type`
),

RankedProducts AS (
    SELECT
        `Item Type`,
        Total_Sales,

        DENSE_RANK() OVER (
            ORDER BY Total_Sales DESC
        ) AS Sales_Rank

    FROM ProductSales
),

Contribution AS (
    SELECT
        `Item Type`,
        Sales_Rank,
        Total_Sales,

        Total_Sales * 100.0 /
        SUM(Total_Sales) OVER()
            AS Sales_Contribution_Percentage

    FROM RankedProducts
)

SELECT
    Sales_Rank,
    `Item Type`,

    CAST(
        Total_Sales
        AS DECIMAL(12,2)
    ) AS Total_Sales,

    CAST(
        Sales_Contribution_Percentage
        AS DECIMAL(10,2)
    ) AS Sales_Contribution_Percentage,

    CAST(
        SUM(Sales_Contribution_Percentage)
        OVER (
            ORDER BY Sales_Rank
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        )
        AS DECIMAL(10,2)
    ) AS Cumulative_Sales_Percentage

FROM Contribution

ORDER BY Sales_Rank;


-- 8.4 Outlet location ranking

WITH LocationPerformance AS (
    SELECT
        `Outlet Location Type`,

        COUNT(DISTINCT `Outlet Identifier`)
            AS No_Of_Outlets,

        SUM(`Total Sales`)
            AS Total_Sales,

        AVG(`Rating`)
            AS Avg_Rating

    FROM blinkit_data

    GROUP BY `Outlet Location Type`
),

RankedLocations AS (
    SELECT
        `Outlet Location Type`,
        No_Of_Outlets,
        Total_Sales,
        Avg_Rating,

        Total_Sales / No_Of_Outlets
            AS Sales_Per_Outlet,

        DENSE_RANK() OVER (
            ORDER BY Total_Sales DESC
        ) AS Sales_Rank,

        DENSE_RANK() OVER (
            ORDER BY Total_Sales / No_Of_Outlets DESC
        ) AS Productivity_Rank

    FROM LocationPerformance
)

SELECT
    `Outlet Location Type`,
    No_Of_Outlets,

    CAST(
        Total_Sales
        AS DECIMAL(12,2)
    ) AS Total_Sales,

    CAST(
        Sales_Per_Outlet
        AS DECIMAL(12,2)
    ) AS Sales_Per_Outlet,

    CAST(
        Avg_Rating
        AS DECIMAL(10,2)
    ) AS Avg_Rating,

    Sales_Rank,
    Productivity_Rank

FROM RankedLocations

ORDER BY Productivity_Rank;


-- 8.5 Sales and visibility segmentation by product category

WITH ProductPerformance AS (
    SELECT
        `Item Type`,
        SUM(`Total Sales`) AS Total_Sales,
        AVG(`Item Visibility`) AS Avg_Visibility

    FROM blinkit_data

    GROUP BY `Item Type`
),

BenchmarkedProducts AS (
    SELECT
        `Item Type`,
        Total_Sales,
        Avg_Visibility,

        AVG(Total_Sales) OVER()
            AS Avg_Category_Sales,

        AVG(Avg_Visibility) OVER()
            AS Avg_Category_Visibility

    FROM ProductPerformance
)

SELECT
    `Item Type`,

    CAST(
        Total_Sales
        AS DECIMAL(12,2)
    ) AS Total_Sales,

    CAST(
        Avg_Visibility
        AS DECIMAL(10,4)
    ) AS Avg_Visibility,

    CASE
        WHEN Total_Sales >= Avg_Category_Sales
             AND Avg_Visibility >= Avg_Category_Visibility
            THEN 'High Sales - High Visibility'

        WHEN Total_Sales >= Avg_Category_Sales
             AND Avg_Visibility < Avg_Category_Visibility
            THEN 'High Sales - Low Visibility'

        WHEN Total_Sales < Avg_Category_Sales
             AND Avg_Visibility >= Avg_Category_Visibility
            THEN 'Low Sales - High Visibility'

        ELSE 'Low Sales - Low Visibility'
    END AS Visibility_Segment

FROM BenchmarkedProducts

ORDER BY Total_Sales DESC;