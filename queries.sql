

        -- Average PM2.5 by country

select
  country,
  avg(`PM2.5_mg/meter3`) as avg_pm25
from
  air_pollution
group by
  country
order by
  avg(`PM2.5_mg/meter3`) desc;
  
  
        -- Top 5 most polluted countries (1990-2020)

SELECT
  MIN(year_pollution),
  MAX(year_pollution)
from
  air_pollution;
select
  country,
  avg(`PM2.5_mg/meter3`) as avg_pm25
from
  air_pollution
group by
  country
order by
  avg(`PM2.5_mg/meter3`) desc
limit
  5;
  
  
        -- Most polluted country by year
        
SELECT
  year_pollution,
  country,
  avg_pm25
FROM
  (
    SELECT
      year_pollution,
      country,
      AVG(`PM2.5_mg/meter3`) AS avg_pm25,
      ROW_NUMBER() OVER (
        PARTITION BY year_pollution
        ORDER BY
          AVG(`PM2.5_mg/meter3`) DESC
      ) rn
    FROM
      air_pollution
    GROUP BY
      year_pollution,
      country
  ) t
WHERE
  rn = 1
ORDER BY
  year_pollution DESC;
  
  
        -- Simple correlation between PM2.5 and mortality rate
        
SELECT
  MIN(year_mortality),
  MAX(year_mortality)
from
  mortality;
SELECT
  mortality.year_mortality,
  AVG(air_pollution.`PM2.5_mg/meter3`) AS avg_pm25,
  AVG(mortality.rate_per_100000_N) AS avg_mortality
FROM
  mortality
  JOIN air_pollution ON mortality.code_country = air_pollution.code_country
  AND mortality.year_mortality = air_pollution.year_pollution
GROUP BY
  mortality.year_mortality
ORDER BY
  avg_pm25;
  
  
        -- Time evolution (average PM2.5 and mortality per year)

SELECT
  mortality.year_mortality,
  AVG(air_pollution.`PM2.5_mg/meter3`) AS avg_pm25,
  AVG(mortality.rate_per_100000_N) AS avg_mortality
FROM
  mortality
  JOIN air_pollution ON mortality.code_country = air_pollution.code_country
  AND mortality.year_mortality = air_pollution.year_pollution
GROUP BY
  mortality.year_mortality
ORDER BY
  mortality.year_mortality;
  
  
        -- Mortality rate attributed to pollution by country (average over all years)
        
SELECT
  mortality.country,
  AVG(air_pollution.`PM2.5_mg/meter3`) AS avg_pm25,
  AVG(mortality.rate_per_100000_N) AS avg_mortality
FROM
  mortality
  JOIN air_pollution ON mortality.code_country = air_pollution.code_country
GROUP BY
  mortality.country
ORDER BY
  AVG(mortality.rate_per_100000_N) desc;
  
  
        -- Mortality rate attributed to pollution by country and year**
        
SELECT
  mortality.country,
  mortality.year_mortality,
  AVG(air_pollution.`PM2.5_mg/meter3`) AS avg_pm25,
  AVG(mortality.rate_per_100000_N) AS avg_mortality
FROM
  mortality
  JOIN air_pollution ON mortality.code_country = air_pollution.code_country
  AND mortality.year_mortality = air_pollution.year_pollution
GROUP BY
  mortality.country,
  mortality.year_mortality
ORDER BY
  mortality.country,
  AVG(mortality.rate_per_100000_N) desc;
  
  
        -- Countries with the highest mortality linked to PM2.5 (max per country)

SELECT
  country,
  MAX(rate_per_100000_N) AS max_mortality
FROM
  mortality
GROUP BY
  country
ORDER BY
  max_mortality DESC
LIMIT
  1;
  
  
        -- TOP 10 Pays avec plus forte mortalité liée PM2.5
        
SELECT
  country,
  MAX(rate_per_100000_N) AS max_mortality
FROM
  mortality
GROUP BY
  country
ORDER BY
  max_mortality DESC
LIMIT
  10;
  
  
        -- Evolution of mortality linked to pollution by country

SELECT
  mortality.country,
  mortality.year_mortality,
  AVG(air_pollution.`PM2.5_mg/meter3`) AS avg_pm25,
  AVG(mortality.rate_per_100000_N) AS avg_mortality
FROM
  mortality
  JOIN air_pollution ON mortality.code_country = air_pollution.code_country
  AND mortality.year_mortality = air_pollution.year_pollution
GROUP BY
  mortality.country,
  mortality.year_mortality
ORDER BY
  mortality.country,
  mortality.year_mortality;
  
  
        -- Compare PM2.5 and mortality between countries (average)

SELECT
  mortality.country,
  AVG(air_pollution.`PM2.5_mg/meter3`) AS avg_pm25,
  AVG(mortality.rate_per_100000_N) AS avg_mortality
FROM
  mortality
  JOIN air_pollution ON mortality.code_country = air_pollution.code_country
GROUP BY
  mortality.country
ORDER BY
  avg_pm25 DESC;
  
  
        -- Simple correlation between PM2.5 and death rate (per country)

SELECT
  mortality.country,
  AVG(air_pollution.`PM2.5_mg/meter3`) AS avg_pm25,
  AVG(mortality.rate_per_100000_N) AS avg_mortality
FROM
  mortality
  JOIN air_pollution ON mortality.code_country = air_pollution.code_country
GROUP BY
  mortality.country;
  
  
        -- 3-year period evolution (moving average PM2.5 and mortality)

SELECT
  mortality.country,
  mortality.year_mortality,
  AVG(air_pollution.`PM2.5_mg/meter3`) OVER (
    PARTITION BY mortality.country
    ORDER BY
      mortality.year_mortality ROWS BETWEEN 2 PRECEDING
      AND CURRENT ROW
  ) AS moving_avg_pm25,
  AVG(mortality.rate_per_100000_N) OVER (
    PARTITION BY mortality.country
    ORDER BY
      mortality.year_mortality ROWS BETWEEN 2 PRECEDING
      AND CURRENT ROW
  ) AS moving_avg_mortality
FROM
  mortality
  JOIN air_pollution ON mortality.code_country = air_pollution.code_country
  AND mortality.year_mortality = air_pollution.year_pollution
ORDER BY
  mortality.country,
  mortality.year_mortality;
  
  
        -- Countries with the strongest decrease in mortality and PM2.5

WITH country_trends AS (
  SELECT
    mortality.country,
    MIN(mortality.rate_per_100000_N) AS min_mortality,
    MAX(mortality.rate_per_100000_N) AS max_mortality,
    MIN(air_pollution.`PM2.5_mg/meter3`) AS min_pm25,
    MAX(air_pollution.`PM2.5_mg/meter3`) AS max_pm25
  FROM
    mortality
    JOIN air_pollution ON mortality.code_country = air_pollution.code_country
    AND mortality.year_mortality = air_pollution.year_pollution
  GROUP BY
    mortality.country
)
SELECT
  country,
  max_mortality - min_mortality AS mortality_drop,
  max_pm25 - min_pm25 AS pm25_drop
FROM
  country_trends
ORDER BY
  mortality_drop DESC,
  pm25_drop DESC
LIMIT
  10;
  
  