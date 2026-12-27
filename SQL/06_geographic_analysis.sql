USE olist_ecommerce;

DESCRIBE geolocation;
DESCRIBE customers;
DESCRIBE sellers;




CREATE TABLE geolocation_by_zip AS
SELECT
    geolocation_zip_code_prefix,
    AVG(geolocation_lat) AS latitude,
    AVG(geolocation_lng) AS longitude,
    COUNT(*) AS coordinate_records
FROM geolocation
WHERE geolocation_zip_code_prefix IS NOT NULL
  AND geolocation_lat IS NOT NULL
  AND geolocation_lng IS NOT NULL
GROUP BY geolocation_zip_code_prefix;




SELECT
    COUNT(*) AS total_zip_prefixes,
    COUNT(latitude) AS valid_latitudes,
    COUNT(longitude) AS valid_longitudes,
    MIN(latitude) AS min_latitude,
    MAX(latitude) AS max_latitude,
    MIN(longitude) AS min_longitude,
    MAX(longitude) AS max_longitude
FROM geolocation_by_zip;




SELECT *
FROM geolocation_by_zip
ORDER BY coordinate_records DESC
LIMIT 10;




DROP TABLE IF EXISTS geolocation_zip;

CREATE TABLE geolocation_zip (
    geolocation_zip_code_prefix INT PRIMARY KEY,
    latitude DECIMAL(13,10),
    longitude DECIMAL(13,10),
    coordinate_records INT
);

INSERT INTO geolocation_zip (
    geolocation_zip_code_prefix,
    latitude,
    longitude,
    coordinate_records
)
SELECT
    geolocation_zip_code_prefix,
    AVG(geolocation_lat),
    AVG(geolocation_lng),
    COUNT(*)
FROM geolocation
WHERE geolocation_lat IS NOT NULL
  AND geolocation_lng IS NOT NULL
GROUP BY geolocation_zip_code_prefix;




SELECT
    COUNT(*) AS total_zip_prefixes,
    COUNT(latitude) AS valid_latitudes,
    COUNT(longitude) AS valid_longitudes,
    MIN(latitude) AS min_latitude,
    MAX(latitude) AS max_latitude,
    MIN(longitude) AS min_longitude,
    MAX(longitude) AS max_longitude
FROM geolocation_zip;




SHOW WARNINGS;




SELECT
    COUNT(*) AS total_records,

    SUM(
        CASE
            WHEN geolocation_lat NOT BETWEEN -34 AND 6
              OR geolocation_lng NOT BETWEEN -74 AND -34
            THEN 1 ELSE 0
        END
    ) AS outside_brazil,

    SUM(
        CASE
            WHEN geolocation_lat BETWEEN -34 AND 6
             AND geolocation_lng BETWEEN -74 AND -34
            THEN 1 ELSE 0
        END
    ) AS within_brazil

FROM geolocation
WHERE geolocation_lat IS NOT NULL
  AND geolocation_lng IS NOT NULL;
  
  
  
  
DROP TABLE IF EXISTS geolocation_zip;

CREATE TABLE geolocation_zip (
    geolocation_zip_code_prefix INT PRIMARY KEY,
    latitude DECIMAL(13,10),
    longitude DECIMAL(13,10),
    coordinate_records INT
);

INSERT INTO geolocation_zip (
    geolocation_zip_code_prefix,
    latitude,
    longitude,
    coordinate_records
)
SELECT
    geolocation_zip_code_prefix,
    AVG(geolocation_lat),
    AVG(geolocation_lng),
    COUNT(*)
FROM geolocation
WHERE geolocation_lat BETWEEN -34 AND 6
  AND geolocation_lng BETWEEN -74 AND -34
GROUP BY geolocation_zip_code_prefix;




SELECT
    COUNT(*) AS total_zip_prefixes,
    COUNT(latitude) AS valid_latitudes,
    COUNT(longitude) AS valid_longitudes,
    MIN(latitude) AS min_latitude,
    MAX(latitude) AS max_latitude,
    MIN(longitude) AS min_longitude,
    MAX(longitude) AS max_longitude
FROM geolocation_zip;




-- Rebuild the ZIP-level geolocation table with sufficient decimal precision for accurate coordinates.

DROP TABLE IF EXISTS geolocation_zip;

CREATE TABLE geolocation_zip (
    geolocation_zip_code_prefix INT PRIMARY KEY,
    latitude DECIMAL(12,8),
    longitude DECIMAL(12,8),
    coordinate_records INT
);

INSERT INTO geolocation_zip (
    geolocation_zip_code_prefix,
    latitude,
    longitude,
    coordinate_records
)
SELECT
    geolocation_zip_code_prefix,
    AVG(geolocation_lat),
    AVG(geolocation_lng),
    COUNT(*)
FROM geolocation
WHERE geolocation_lat BETWEEN -34 AND 6
  AND geolocation_lng BETWEEN -74 AND -34
GROUP BY geolocation_zip_code_prefix;




-- Check the number of ZIP prefixes and verify that all coordinates are within Brazil's approximate bounds.

SELECT
    COUNT(*) AS total_zip_prefixes,
    COUNT(latitude) AS valid_latitudes,
    COUNT(longitude) AS valid_longitudes,
    MIN(latitude) AS min_latitude,
    MAX(latitude) AS max_latitude,
    MIN(longitude) AS min_longitude,
    MAX(longitude) AS max_longitude
FROM geolocation_zip;




-- Check the data types and precision of the aggregated ZIP-code coordinates.
DESCRIBE geolocation_zip;



-- Increase coordinate precision to preserve the original latitude and longitude values.
ALTER TABLE geolocation_zip
MODIFY latitude DECIMAL(16,12),
MODIFY longitude DECIMAL(16,12);




-- Verify the updated coordinate column precision and confirm the aggregated ZIP-code count.
DESCRIBE geolocation_zip;

SELECT COUNT(*) AS total_zip_prefixes
FROM geolocation_zip;




-- Verify that every aggregated ZIP prefix has valid coordinates within Brazil's approximate geographic boundaries.
SELECT
    COUNT(*) AS total_records,
    SUM(latitude IS NULL) AS missing_latitudes,
    SUM(longitude IS NULL) AS missing_longitudes,
    SUM(
        latitude NOT BETWEEN -34 AND 6
        OR longitude NOT BETWEEN -74 AND -34
    ) AS outside_brazil
FROM geolocation_zip;




-- Validate coordinate completeness and geographic ranges in the aggregated ZIP-code table.
SELECT
    COUNT(*) AS total_zip_prefixes,
    COUNT(latitude) AS valid_latitudes,
    COUNT(longitude) AS valid_longitudes,
    MIN(latitude) AS min_latitude,
    MAX(latitude) AS max_latitude,
    MIN(longitude) AS min_longitude,
    MAX(longitude) AS max_longitude
FROM geolocation_zip;