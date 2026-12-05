DELIMITER //

CREATE FUNCTION count_athletes(p_group_id INT)
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_count INT;

    SELECT COUNT(*)
    INTO v_count
    FROM athletes
    WHERE group_id = p_group_id;

    RETURN v_count;
END //


CREATE FUNCTION count_attendance(p_status VARCHAR(30))
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_count INT;

    SELECT COUNT(*)
    INTO v_count
    FROM attendance
    WHERE attendance_status = p_status;

    RETURN v_count;
END //

DELIMITER ;
