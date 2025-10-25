CREATE TABLE instagram_data (
    Date DATE,
    Impressions INT,
    From_Home INT,
    From_Hashtags INT,
    From_Explore INT,
    From_Other INT,
    Saves INT,
    Comments INT,
    Shares INT,
    Likes INT,
    Profile_Visits INT,
    Follows INT,
    Conversion_Rate FLOAT,
    Caption TEXT,
    Hashtags TEXT
);
--------------------------------------------------------------------------------------------------------------------------------------
--Exploratory Data Analysis using SQL--

--First, we will fetch the first five rows of the dataset--
SELECT * 
FROM instagram_data 
LIMIT 5;

--Let’s have a look at the summary statistics of the data--
SELECT 
    COUNT(*) AS Total_Posts,
    AVG(Impressions) AS Avg_Impressions,
    MAX(Likes) AS Max_Likes,
    MIN(Likes) AS Min_Likes
FROM instagram_data;

--Identifying Missing Data(if the data has any missing values)--
SELECT 
    COUNT(*) AS Total_Rows,
    SUM(CASE WHEN Caption IS NULL OR Caption = '' THEN 1 ELSE 0 END) AS Missing_Caption,
    SUM(CASE WHEN Hashtags IS NULL OR Hashtags = '' THEN 1 ELSE 0 END) AS Missing_Hashtags,
    SUM(CASE WHEN Conversion_Rate IS NULL THEN 1 ELSE 0 END) AS Missing_Conversion_Rate
FROM instagram_data;

--Analyzing Distribution(have a look at the post type distribution)--
SELECT 
    Hashtags,
    COUNT(*) AS Frequency
FROM instagram_data
GROUP BY Hashtags
ORDER BY Frequency DESC;

--Analyzing Engagement Metrics(have a look at the engagement metrics)
SELECT 
    Date,
    Likes / NULLIF(Impressions, 0) AS Likes_Per_Impression,
    Saves / NULLIF(Impressions, 0) AS Saves_Per_Impression
FROM instagram_data
LIMIT 5;

--Analyzing Trends over Time--
SELECT 
    Date,
    SUM(Impressions) AS Total_Impressions,
    SUM(Likes) AS Total_Likes
FROM instagram_data
GROUP BY Date
ORDER BY Date ASC;

--Identifying Outliers(The last step in this EDA is to detect outliers)--
WITH stats AS (
    SELECT 
        PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY Likes) AS Q1,
        PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY Likes) AS Q3
    FROM instagram_data
),
iqr_calc AS (
    SELECT 
        Q1,
        Q3,
        (Q3 - Q1) AS IQR
    FROM stats
)
SELECT 
    i.Date,
    i.Likes,
    i.Impressions,
    i.Comments,
    i.Saves,
    i.Follows,
    i.Conversion_Rate
FROM instagram_data i, iqr_calc
WHERE 
    i.Likes < (iqr_calc.Q1 - 1.5 * iqr_calc.IQR)
    OR i.Likes > (iqr_calc.Q3 + 1.5 * iqr_calc.IQR)
ORDER BY i.Likes DESC;





























