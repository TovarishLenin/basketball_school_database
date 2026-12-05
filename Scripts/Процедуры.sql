
CREATE TABLE IF NOT EXISTS procedure_log (
    id INT AUTO_INCREMENT PRIMARY KEY,
    log_date DATE NOT NULL
) ENGINE = InnoDB;

DROP PROCEDURE IF EXISTS get_stats;
DROP PROCEDURE IF EXISTS add_log;

DELIMITER //

CREATE PROCEDURE get_stats()
BEGIN
    DECLARE v_avg DECIMAL(10,1);
    DECLARE v_sum INT;
    DECLARE v_max INT;
    DECLARE v_min INT;

    SELECT
        ROUND(AVG(duration_minutes), 1),
        SUM(duration_minutes),
        MAX(duration_minutes),
        MIN(duration_minutes)
    INTO v_avg, v_sum, v_max, v_min
    FROM trainings
    WHERE training_status = 'Проведена';

    SELECT
        v_avg AS average_duration,
        v_sum AS total_duration,
        v_max AS maximum_duration,
        v_min AS minimum_duration;
END //

 
CREATE PROCEDURE add_log()
BEGIN
    DECLARE v_today DATE;

    SET v_today = CURDATE();

    INSERT INTO procedure_log (log_date)
    VALUES (v_today);

    SELECT v_today AS added_date;
END //

DELIMITER ;