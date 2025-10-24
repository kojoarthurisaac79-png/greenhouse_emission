USE green_house_db;
SHOW COLUMNS FROM greenhouse_emission;

-- ALTER TABLE greenhouse_emission
-- CHANGE `Country Name` country_name TEXT,
-- CHANGE `Series Name` series_name TEXT,
-- CHANGE `2018` year_2018 DOUBLE,
-- CHANGE `2019` year_2019 DOUBLE,
-- CHANGE `2020` year_2020 DOUBLE,
-- CHANGE `2021` year_2021 DOUBLE,
-- CHANGE `2022` year_2022 DOUBLE,
-- CHANGE `2023` year_2023 DOUBLE;

SELECT * FROM greenhouse_emission;

SELECT country_name, year_2023 FROM greenhouse_emission;

SELECT country_name, year_2023
FROM greenhouse_emission
ORDER BY year_2023 DESC
LIMIT 20;

SELECT AVG(year_2019) AS avg_emission_2019
FROM greenhouse_emission;

SELECT country_name, year_2020
FROM greenhouse_emission
WHERE year_2020 > 1000000;

SELECT country_name,
       year_2023 - year_2022 AS growth
FROM greenhouse_emission;

CREATE VIEW emission_trends AS
SELECT country_name, series_name, year_2018, year_2019, year_2020, year_2021, year_2022, year_2023
FROM greenhouse_emission;

SELECT * FROM emission_trends;

SELECT * FROM emission_trends
WHERE country_name = 'Ghana';


CREATE INDEX idx_country_name
ON greenhouse_emission (country_name);

SELECT 'Algeria',year_2018   FROM greenhouse_emission LIMIT 10;


DELIMITER //
CREATE PROCEDURE get_country_emission(IN country VARCHAR(100))
BEGIN
  SELECT * FROM greenhouse_emission
  WHERE country_name = country;
END //
DELIMITER ;

CALL get_country_emission('Ghana');

SELECT 
    country_name,
    (year_2018 + year_2019 + year_2020 + year_2021 + year_2022 + year_2023) AS total_emission
FROM greenhouse_emission;
 
SELECT country_name, year_2023
FROM greenhouse_emission
ORDER BY year_2023 DESC
LIMIT 1;

WITH total_cte AS (
    SELECT 
        country_name,
        (year_2018 + year_2019 + year_2020 + year_2021 + year_2022 + year_2023) AS total_emission
    FROM greenhouse_emission
)
SELECT * 
FROM total_cte
ORDER BY total_emission DESC
LIMIT 10;

SELECT 
    country_name, 
    year_2023,
    ROW_NUMBER() OVER (ORDER BY year_2023 DESC) AS rank_2023
FROM greenhouse_emission;

SELECT country_name, year_2023
FROM greenhouse_emission
ORDER BY year_2023 ASC
LIMIT 5;

SELECT 
    country_name,
    ((year_2023 - year_2022) / year_2022) * 100 AS percent_change
FROM greenhouse_emission
WHERE year_2022 IS NOT NULL AND year_2022 != 0;

CREATE VIEW emission_growth AS
SELECT 
    country_name,
    year_2019 - year_2018 AS growth_2019,
    year_2020 - year_2019 AS growth_2020,
    year_2021 - year_2020 AS growth_2021,
    year_2022 - year_2021 AS growth_2022,
    year_2023 - year_2022 AS growth_2023
FROM greenhouse_emission;

SELECT * 
FROM emission_growth
WHERE growth_2023 > 0;

SELECT *
FROM greenhouse_emission
WHERE year_2023 IS NULL;

SELECT COUNT(*) AS complete_rows
FROM greenhouse_emission
WHERE year_2018 IS NOT NULL
  AND year_2019 IS NOT NULL
  AND year_2020 IS NOT NULL
  AND year_2021 IS NOT NULL
  AND year_2022 IS NOT NULL
  AND year_2023 IS NOT NULL;
  
  CREATE TABLE emission_log (
    id INT AUTO_INCREMENT PRIMARY KEY,
    country_name VARCHAR(255),
    updated_year INT,
    old_value DOUBLE,
    new_value DOUBLE,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

DELIMITER //
CREATE TRIGGER after_update_emission
AFTER UPDATE ON greenhouse_emission
FOR EACH ROW
BEGIN
  IF OLD.year_2023 <> NEW.year_2023 THEN
    INSERT INTO emission_log(country_name, updated_year, old_value, new_value)
    VALUES (NEW.country_name, 2023, OLD.year_2023, NEW.year_2023);
  END IF;
END //
DELIMITER ;

SELECT * FROM emission_log;

DELIMITER //
CREATE PROCEDURE top_emitters(IN year_column VARCHAR(20), IN limit_num INT)
BEGIN
  SET @query = CONCAT('SELECT country_name, ', year_column, 
  ' FROM greenhouse_emission ORDER BY ', year_column, ' DESC LIMIT ', limit_num);
  PREPARE stmt FROM @query;
  EXECUTE stmt;
  DEALLOCATE PREPARE stmt;
END //
DELIMITER ;

CALL top_emitters('year_2023', 10);

SELECT 
    AVG(year_2018) AS avg_2018,
    AVG(year_2019) AS avg_2019,
    AVG(year_2020) AS avg_2020,
    AVG(year_2021) AS avg_2021,
    AVG(year_2022) AS avg_2022,
    AVG(year_2023) AS avg_2023
FROM greenhouse_emission;

CREATE TABLE emission_summary AS
SELECT 
    country_name,
    (year_2018 + year_2019 + year_2020 + year_2021 + year_2022 + year_2023) AS total_emission
FROM greenhouse_emission;

SELECT g.country_name, g.year_2023
FROM greenhouse_emission AS g
INNER JOIN emission_summary AS c
ON g.country_name = c.country_name;

WITH ranked AS (
  SELECT 
    country_name, year_2023,
    DENSE_RANK() OVER (ORDER BY year_2023 DESC) AS rank_2023
  FROM greenhouse_emission
)
SELECT * FROM ranked WHERE rank_2023 <= 5;

SET SQL_SAFE_UPDATES=0;

DELETE FROM greenhouse_emission
WHERE year_2018 IS NULL
  AND year_2019 IS NULL
  AND year_2020 IS NULL
  AND year_2021 IS NULL
  AND year_2022 IS NULL
  AND year_2023 IS NULL;
  
  ALTER TABLE greenhouse_emission
ADD avg_emission DOUBLE;

UPDATE greenhouse_emission
SET avg_emission = (year_2018 + year_2019 + year_2020 + year_2021 + year_2022 + year_2023) / 6;

SELECT country_name, avg_emission
FROM greenhouse_emission
ORDER BY avg_emission DESC
LIMIT 10;