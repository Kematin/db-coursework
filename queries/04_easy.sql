-- Сколько активных карточек имеют известный и неизвестный возраст? Нулевой возраст считается известным.
SELECT count(*) AS active_count, count(age_months) AS known_age_count,
       count(*) - count(age_months) AS unknown_age_count,
       round(avg(age_months), 2) AS average_age_months
FROM pet WHERE is_active;
