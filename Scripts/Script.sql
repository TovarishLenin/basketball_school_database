ALTER TABLE `groups`
    ADD COLUMN athlete_count INT NOT NULL DEFAULT 0;

-- Сразу считаем спортсменов, которые уже были в базе до создания триггеров.
UPDATE `groups` g
SET athlete_count = (
    SELECT COUNT(*)
    FROM athletes a
    WHERE a.group_id = g.group_id
);