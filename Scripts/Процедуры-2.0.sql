
CREATE TABLE IF NOT EXISTS procedure_log (
    id INT AUTO_INCREMENT PRIMARY KEY,
    log_date DATE NOT NULL
) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS procedure_log_backup LIKE procedure_log;

DROP PROCEDURE IF EXISTS get_stats;
DROP PROCEDURE IF EXISTS add_log;


DELIMITER //


CREATE PROCEDURE get_stats()
BEGIN
    DECLARE v_done BOOLEAN DEFAULT FALSE;
    DECLARE v_duration INT;
    DECLARE v_sum INT DEFAULT 0;
    DECLARE v_count INT DEFAULT 0;
    DECLARE v_max INT;
    DECLARE v_min INT;

    DECLARE training_cursor CURSOR FOR
        SELECT duration_minutes
        FROM trainings
        WHERE training_status = 'Проведена';

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = TRUE;

    OPEN training_cursor;

    calculate_stats: LOOP
        FETCH training_cursor INTO v_duration;

        IF v_done THEN
            LEAVE calculate_stats;
        END IF;

        SET v_sum = v_sum + v_duration;

        IF v_count = 0 OR v_duration > v_max THEN
            SET v_max = v_duration;
        END IF;

        IF v_count = 0 OR v_duration < v_min THEN
            SET v_min = v_duration;
        END IF;

        SET v_count = v_count + 1;
    END LOOP;

    CLOSE training_cursor;

    SELECT
        ROUND(v_sum / NULLIF(v_count, 0), 1) AS average_duration,
        v_sum AS total_duration,
        v_max AS maximum_duration,
        v_min AS minimum_duration;
END //


CREATE PROCEDURE add_log()
BEGIN
    DECLARE v_today DATE;
    DECLARE v_done BOOLEAN DEFAULT FALSE;
    DECLARE v_id INT;
    DECLARE v_log_date DATE;

    DECLARE log_cursor CURSOR FOR
        SELECT id, log_date
        FROM procedure_log;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = TRUE;

    SET v_today = CURDATE();

    INSERT INTO procedure_log (log_date)
    VALUES (v_today);

    DELETE FROM procedure_log_backup;

    OPEN log_cursor;

    copy_log: LOOP
        FETCH log_cursor INTO v_id, v_log_date;

        IF v_done THEN
            LEAVE copy_log;
        END IF;

        INSERT INTO procedure_log_backup (id, log_date)
        VALUES (v_id, v_log_date);
    END LOOP;

    CLOSE log_cursor;

    SELECT v_today AS added_date;
END //

DELIMITER ;
