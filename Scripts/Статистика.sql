SELECT * FROM v_shot_tests_clean
WHERE shots_made NOT BETWEEN 0 AND 20;


SELECT COUNT(*) AS observations, ROUND(AVG(shots_made), 2) AS mean_value,
       ROUND(STDDEV_POP(shots_made), 2) AS standard_deviation,
       MIN(shots_made) AS minimum, MAX(shots_made) AS maximum
FROM v_shot_tests_clean
WHERE test_date IS NOT NULL AND shots_made BETWEEN 0 AND 20;


SELECT shots_made AS mode_value, COUNT(*) AS frequency
FROM v_shot_tests_clean
WHERE test_date IS NOT NULL AND shots_made BETWEEN 0 AND 20
GROUP BY shots_made
ORDER BY frequency DESC, shots_made
LIMIT 1;


WITH distribution AS (
    SELECT shots_made,
           NTILE(2) OVER (ORDER BY shots_made) AS half_number,
           NTILE(4) OVER (ORDER BY shots_made) AS quarter_number
    FROM v_shot_tests_clean
    WHERE test_date IS NOT NULL AND shots_made BETWEEN 0 AND 20
)
SELECT MAX(CASE WHEN quarter_number = 1 THEN shots_made END) AS q1,
       CASE WHEN COUNT(*) % 2 = 1
            THEN MAX(CASE WHEN half_number = 1 THEN shots_made END)
            ELSE (MAX(CASE WHEN half_number = 1 THEN shots_made END)
                + MIN(CASE WHEN half_number = 2 THEN shots_made END)) / 2
       END AS median,
       MAX(CASE WHEN quarter_number = 3 THEN shots_made END) AS q3
FROM distribution;


SELECT athlete_id, full_name, group_name, test_date, shots_made,
       ROW_NUMBER() OVER (
           PARTITION BY athlete_id ORDER BY test_date
       ) AS test_number,
       DENSE_RANK() OVER (
           PARTITION BY group_name ORDER BY shots_made DESC
       ) AS rank_in_group,
       NTILE(4) OVER (ORDER BY shots_made DESC) AS result_quarter,
       LAG(shots_made) OVER (
           PARTITION BY athlete_id ORDER BY test_date
       ) AS previous_result,
       ROUND(AVG(shots_made) OVER (
           PARTITION BY athlete_id ORDER BY test_date
           ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
       ), 2) AS moving_average_last_3
FROM v_shot_tests_clean
WHERE test_date IS NOT NULL AND shots_made BETWEEN 0 AND 20
ORDER BY athlete_id, test_date;
