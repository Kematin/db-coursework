-- Все данные вымышлены. Фиксированные даты делают результаты воспроизводимыми.
INSERT INTO account (email, first_name, last_name, bio, is_active, created_at)
SELECT 'person' || n || '@example.org', 'Person ' || n,
       CASE WHEN n % 4 = 0 THEN NULL ELSE 'Family ' || n END,
       CASE WHEN n % 3 = 0 THEN NULL ELSE 'Looking for a companion' END,
       n <> 18, timestamptz '2026-01-01 09:00+00' + n * interval '1 day'
FROM generate_series(1, 18) AS g(n);

INSERT INTO pet (account_id, name, species, age_months, bio, is_active, created_at)
SELECT 1 + (n - 1) % 10, 'Pet ' || n,
       CASE WHEN n <= 12 THEN 'cat' WHEN n <= 18 THEN 'dog' ELSE 'rabbit' END,
       CASE WHEN n = 1 THEN 0 WHEN n = 2 THEN 360 WHEN n % 7 = 0 THEN NULL ELSE n * 3 END,
       CASE WHEN n % 4 = 0 THEN NULL ELSE 'Needs a caring home' END,
       n NOT IN (20, 24), timestamptz '2026-02-01 10:00+00' + n * interval '1 day'
FROM generate_series(1, 24) AS g(n);

-- URLs are fictional examples; several pets have two photos, and four have none.
INSERT INTO pet_photo (pet_id, url, sort_order, caption, created_at)
SELECT pet_id, 'https://example.org/pets/' || pet_id || '/1.jpg', 1,
       CASE WHEN pet_id % 4 = 0 THEN NULL ELSE 'Portrait of ' || name END,
       timestamptz '2026-03-01 09:00+00'
FROM pet WHERE pet_id <= 20;

INSERT INTO pet_photo (pet_id, url, sort_order, caption, created_at)
SELECT pet_id, 'https://example.org/pets/' || pet_id || '/2.jpg', 2,
       'Playing', timestamptz '2026-03-02 09:00+00'
FROM pet WHERE pet_id <= 6;

INSERT INTO swipe (account_id, pet_id, direction, created_at)
SELECT a, p, CASE WHEN (a + p) % 4 = 0 THEN 'dislike' ELSE 'like' END,
       timestamptz '2026-03-01 12:00+00' + (a + p) * interval '1 hour'
FROM generate_series(11, 16) AS u(a)
CROSS JOIN generate_series(1, 12) AS pets(p)
WHERE (a + p) % 3 <> 0;

INSERT INTO meeting (account_id, pet_id, period, status, location, notes, created_at)
SELECT 11 + (n - 1) % 6, 1 + (n - 1) % 10,
       tstzrange(timestamptz '2026-04-01 10:00+00' + (n - 1) * interval '1 day',
                  timestamptz '2026-04-01 10:00+00' + (n - 1) * interval '1 day'
                    + CASE WHEN n = 1 THEN interval '15 minutes' WHEN n = 2 THEN interval '2 hours' ELSE interval '1 hour' END, '[)'),
       CASE WHEN n <= 6 THEN 'completed' WHEN n % 4 = 0 THEN 'cancelled' ELSE 'scheduled' END,
       'Adoption center ' || (1 + n % 3), NULL,
       timestamptz '2026-03-20 09:00+00'
FROM generate_series(1, 12) AS g(n);
ANALYZE;
