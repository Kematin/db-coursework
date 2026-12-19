-- Проверки выполняются в транзакции и не меняют демонстрационные данные.
BEGIN;
DO $$
DECLARE n integer;
BEGIN
    IF (SELECT count(*) FROM account) < 15 OR (SELECT count(*) FROM pet) < 15
       OR (SELECT count(*) FROM pet_photo) < 9
       OR (SELECT count(*) FROM swipe) < 9 OR (SELECT count(*) FROM meeting) < 9 THEN
        RAISE EXCEPTION 'Insufficient seed data';
    END IF;
    BEGIN
        INSERT INTO account (email, first_name) VALUES ('person1@example.org', 'Duplicate');
        RAISE EXCEPTION 'UNIQUE failed';
    EXCEPTION WHEN unique_violation THEN NULL; END;
    BEGIN
        INSERT INTO pet (account_id, name, species) VALUES (999999, 'Orphan', 'cat');
        RAISE EXCEPTION 'FK failed';
    EXCEPTION WHEN foreign_key_violation THEN NULL; END;
    BEGIN
        INSERT INTO pet (account_id, name, species, age_months) VALUES (1, 'Invalid', 'cat', 361);
        RAISE EXCEPTION 'CHECK failed';
    EXCEPTION WHEN check_violation THEN NULL; END;
    BEGIN
        INSERT INTO pet_photo (pet_id, url, sort_order) VALUES (999999, 'https://example.org/orphan.jpg', 1);
        RAISE EXCEPTION 'Photo FK failed';
    EXCEPTION WHEN foreign_key_violation THEN NULL; END;
    BEGIN
        INSERT INTO pet_photo (pet_id, url, sort_order) VALUES (1, 'http://example.org/invalid.jpg', 3);
        RAISE EXCEPTION 'Photo URL CHECK failed';
    EXCEPTION WHEN check_violation THEN NULL; END;
    BEGIN
        INSERT INTO pet_photo (pet_id, url, sort_order) VALUES (1, 'https://example.org/invalid.jpg', 0);
        RAISE EXCEPTION 'Photo order CHECK failed';
    EXCEPTION WHEN check_violation THEN NULL; END;
    BEGIN
        INSERT INTO pet_photo (pet_id, url, sort_order) VALUES (1, 'https://example.org/duplicate.jpg', 1);
        RAISE EXCEPTION 'Photo order UNIQUE failed';
    EXCEPTION WHEN unique_violation THEN NULL; END;
    BEGIN
        INSERT INTO pet_photo (pet_id, url, sort_order) VALUES (1, 'https://example.org/pets/1/1.jpg', 3);
        RAISE EXCEPTION 'Photo URL UNIQUE failed';
    EXCEPTION WHEN unique_violation THEN NULL; END;
    BEGIN
        INSERT INTO swipe (account_id, pet_id, direction)
        SELECT account_id, pet_id, direction FROM swipe LIMIT 1;
        RAISE EXCEPTION 'Swipe UNIQUE failed';
    EXCEPTION WHEN unique_violation THEN NULL; END;
    BEGIN
        INSERT INTO meeting (account_id, pet_id, period, location)
        VALUES (18, 1, tstzrange('2026-04-01 10:05+00', '2026-04-01 10:30+00', '[)'), 'Conflict');
        RAISE EXCEPTION 'Pet EXCLUDE failed';
    EXCEPTION WHEN exclusion_violation THEN NULL; END;
    BEGIN
        INSERT INTO meeting (account_id, pet_id, period, location)
        VALUES (11, 24, tstzrange('2026-04-01 10:05+00', '2026-04-01 10:30+00', '[)'), 'Conflict');
        RAISE EXCEPTION 'Account EXCLUDE failed';
    EXCEPTION WHEN exclusion_violation THEN NULL; END;
    -- Смежный интервал и отменённое пересечение допустимы.
    INSERT INTO meeting (account_id, pet_id, period, location) VALUES
        (18, 1, tstzrange('2026-04-01 10:15+00', '2026-04-01 10:30+00', '[)'), 'Adjacent');
    INSERT INTO meeting (account_id, pet_id, period, location, status) VALUES
        (18, 1, tstzrange('2026-04-01 10:00+00', '2026-04-01 10:15+00', '[)'), 'Cancelled', 'cancelled');
    SELECT count(*) INTO n FROM account AS a LEFT JOIN pet AS p USING (account_id) WHERE p.pet_id IS NULL;
    IF n = 0 THEN RAISE EXCEPTION 'Missing zero-card boundary'; END IF;
    SELECT count(*) INTO n FROM pet AS p LEFT JOIN pet_photo AS ph USING (pet_id) WHERE ph.pet_photo_id IS NULL;
    IF n = 0 THEN RAISE EXCEPTION 'Missing zero-photo boundary'; END IF;
END $$;
ROLLBACK;
