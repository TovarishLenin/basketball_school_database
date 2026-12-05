SELECT raw_id, athlete_id_raw,
       COALESCE(group_name_raw, 'Нет группы') AS group_name,
       COALESCE(test_date_raw, 'Нет даты') AS test_date,
       COALESCE(result_raw, 'Нет результата') AS result
FROM shot_tests_raw
WHERE ISNULL(group_name_raw) OR ISNULL(test_date_raw) OR ISNULL(result_raw);


SELECT athlete_id_raw, group_name_raw, test_date_raw, result_raw,
       COUNT(*) AS copies
FROM shot_tests_raw
GROUP BY athlete_id_raw, group_name_raw, test_date_raw, result_raw
HAVING COUNT(*) > 1;


SELECT DISTINCT r.group_name_raw AS name_in_csv, g.group_name AS standard_name
FROM shot_tests_raw r
JOIN athletes a ON a.athlete_id = CONVERT(r.athlete_id_raw, UNSIGNED)
JOIN `groups` g ON g.group_id = a.group_id
WHERE ISNULL(r.group_name_raw)
   OR LOWER(r.group_name_raw) <> LOWER(g.group_name)
ORDER BY standard_name, name_in_csv;


CREATE OR REPLACE VIEW v_shot_tests_clean AS
SELECT DISTINCT CONVERT(r.athlete_id_raw, UNSIGNED) AS athlete_id,
       a.full_name, g.group_name,
       STR_TO_DATE(r.test_date_raw, '%d.%m.%Y') AS test_date,
       CONVERT(REPLACE(r.result_raw, ' из 20', ''), SIGNED) AS shots_made
FROM shot_tests_raw r
JOIN athletes a ON a.athlete_id = CONVERT(r.athlete_id_raw, UNSIGNED)
JOIN `groups` g ON g.group_id = a.group_id;


SELECT (SELECT COUNT(*) FROM shot_tests_raw) AS raw_rows,
       (SELECT COUNT(*) FROM v_shot_tests_clean) AS clean_rows;
