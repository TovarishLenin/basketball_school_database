DROP TABLE IF EXISTS shot_tests_raw;

CREATE TABLE shot_tests_raw (
    raw_id INT AUTO_INCREMENT PRIMARY KEY,
    athlete_id_raw VARCHAR(10),
    group_name_raw VARCHAR(50),
    test_date_raw VARCHAR(20),
    result_raw VARCHAR(20)
);

LOAD DATA LOCAL INFILE '/Users/drozdovd3/all/PSU/СУБД/basketball_school_database/data/Результаты_бросков.csv'
INTO TABLE shot_tests_raw
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(athlete_id_raw, @group_name, @test_date, @result)
SET group_name_raw = NULLIF(TRIM(@group_name), ''),
    test_date_raw = NULLIF(TRIM(@test_date), ''),
    result_raw = NULLIF(TRIM(@result), '');

SELECT COUNT(*) AS loaded_rows FROM shot_tests_raw;
