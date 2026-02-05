CREATE DATABASE pollution_health;
USE pollution_health;


        -- Countries table

CREATE TABLE countries (
  code_country VARCHAR(10) PRIMARY KEY,
  country VARCHAR(100)
);

        -- Table n°1 : air_pollution

CREATE TABLE air_pollution (
  Entity VARCHAR(100),
  `Code` VARCHAR(10),
  Year YEAR,
  `PM2.5 air pollution, mean annual exposure (mg/meter3)` DOUBLE
);

select
  *
from
  air_pollution;

-- IMPORT CSV

select
  count(*)
from
  air_pollution;

-- UPDATE TABLE

ALTER TABLE
  air_pollution RENAME COLUMN Entity TO country;
ALTER TABLE
  air_pollution RENAME COLUMN `Code` TO code_country;
ALTER TABLE
  air_pollution RENAME COLUMN Year TO year_pollution;
ALTER TABLE
  air_pollution RENAME COLUMN `PM2.5 air pollution, mean annual exposure (mg/meter3)` TO `PM2.5_mg/meter3`;
ALTER TABLE
  air_pollution
ADD COLUMN id_air_pollution INT AUTO_INCREMENT PRIMARY KEY;

select
  *
from
  air_pollution;


        -- Table n°2 : mortality

CREATE TABLE mortality (
  IND_ID VARCHAR(20),
  IND_CODE CHAR(10),
  IND_UUID CHAR(7),
  IND_PER_CODE CHAR(10),
  DIM_TIME YEAR,
  DIM_TIME_TYPE CHAR(4),
  DIM_GEO_CODE_M49 INT,
  DIM_GEO_CODE_TYPE VARCHAR(20),
  DIM_PUBLISH_STATE_CODE VARCHAR(20),
  IND_NAME VARCHAR(150),
  GEO_NAME_SHORT VARCHAR(100),
  DIM_SEX VARCHAR(15),
  DIM_DEATH_CAUSE_GHE CHAR(9),
  RATE_PER_100000_N FLOAT,
  RATE_PER_100000_NL FLOAT,
  RATE_PER_100000_NU FLOAT
);
desc mortality;

-- IMPORT CSV

SELECT
  COUNT(*)
FROM
  mortality;

-- UPDATE TABLE

ALTER TABLE
  mortality DROP COLUMN IND_ID;
ALTER TABLE
  mortality DROP COLUMN IND_CODE;
ALTER TABLE
  mortality DROP COLUMN IND_UUID;
ALTER TABLE
  mortality DROP COLUMN IND_PER_CODE;
ALTER TABLE
  mortality DROP COLUMN DIM_TIME_TYPE;
ALTER TABLE
  mortality DROP COLUMN DIM_PUBLISH_STATE_CODE;
ALTER TABLE
  mortality DROP COLUMN DIM_DEATH_CAUSE_GHE;
ALTER TABLE
  mortality DROP COLUMN DIM_GEO_CODE_TYPE;
ALTER TABLE
  mortality RENAME COLUMN DIM_TIME TO year_mortality;
ALTER TABLE
  mortality RENAME COLUMN `DIM_GEO_CODE_M49` TO code_geo_mortality;
ALTER TABLE
  mortality RENAME COLUMN IND_NAME TO death_cause;
ALTER TABLE
  mortality RENAME COLUMN GEO_NAME_SHORT TO country;
ALTER TABLE
  mortality RENAME COLUMN DIM_SEX TO sex_dead;
ALTER TABLE
  mortality RENAME COLUMN RATE_PER_100000_N TO rate_per_100000_N;
ALTER TABLE
  mortality RENAME COLUMN RATE_PER_100000_NL TO rate_per_100000_NL;
ALTER TABLE
  mortality RENAME COLUMN RATE_PER_100000_NU TO rate_per_100000_NU;
ALTER TABLE
  mortality
ADD COLUMN id_mortality INT AUTO_INCREMENT PRIMARY KEY;
ALTER TABLE
  mortality
ADD COLUMN code_country VARCHAR(10);

select
  *
from
  mortality;


        -- Fill countries table

INSERT INTO
  countries
SELECT DISTINCT
  code_country,
  country
FROM
  air_pollution
WHERE
  code_country IS NOT NULL;

INSERT IGNORE INTO countries (code_country, country)
SELECT DISTINCT
  code_country,
  country
FROM
  mortality
WHERE
  code_country IS NOT NULL;

select
  *
from
  countries;


        -- Fill mortality.code_country

UPDATE mortality m
JOIN countries c ON m.country LIKE CONCAT('%', c.country, '%')
SET m.code_country = c.code_country;

UPDATE mortality
SET code_country = UPPER(LEFT(REPLACE(country, ' ', ''), 3))
WHERE code_country IS NULL;


        -- Add foreign keys

ALTER TABLE
  air_pollution
ADD CONSTRAINT fk_air_pollution_country FOREIGN KEY (code_country) REFERENCES countries(code_country);

ALTER TABLE
  mortality
ADD CONSTRAINT fk_mortality_country FOREIGN KEY (code_country) REFERENCES countries(code_country);


        -- Create indexes

CREATE INDEX idx_air_pollution_year ON air_pollution(year_pollution);
CREATE INDEX idx_mortality_year ON mortality(year_mortality);
