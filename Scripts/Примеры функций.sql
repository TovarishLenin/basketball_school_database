CALL get_stats();

CALL add_log();

SELECT * FROM procedure_log;

SELECT count_athletes(1) AS athletes_in_group_1;

SELECT count_attendance('Присутствовал') AS present_count;