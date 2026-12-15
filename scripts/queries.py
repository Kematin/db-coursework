from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
QUERIES = [
('easy', 'Какие активные кошки имеют известный возраст от 0 до 36 месяцев? Границы включены.', """SELECT pet_id, name, age_months
FROM pet
WHERE is_active AND species = 'cat' AND age_months BETWEEN 0 AND 36
ORDER BY age_months, pet_id;"""),
('easy', 'Какие пять активных карточек опубликованы последними?', """SELECT pet_id, name, species, created_at
FROM pet WHERE is_active
ORDER BY created_at DESC, pet_id DESC LIMIT 5;"""),
('easy', 'Какие виды животных представлены среди активных карточек?', """SELECT DISTINCT species
FROM pet WHERE is_active
ORDER BY species;"""),
('easy', 'Сколько активных карточек имеют известный и неизвестный возраст? Нулевой возраст считается известным.', """SELECT count(*) AS active_count, count(age_months) AS known_age_count,
       count(*) - count(age_months) AS unknown_age_count,
       round(avg(age_months), 2) AS average_age_months
FROM pet WHERE is_active;"""),
('medium', 'Как связаться с владельцами активных кошек? Вывести карточку и email владельца.', """SELECT p.pet_id, p.name, a.first_name, a.email
FROM pet AS p JOIN account AS a USING (account_id)
WHERE p.is_active AND a.is_active AND p.species = 'cat'
ORDER BY p.pet_id;"""),
('medium', 'Сколько активных карточек у каждого пользователя, включая пользователей без карточек?', """SELECT a.account_id, a.first_name, count(p.pet_id) AS active_pets
FROM account AS a
LEFT JOIN pet AS p ON p.account_id = a.account_id AND p.is_active
GROUP BY a.account_id, a.first_name
ORDER BY active_pets DESC, a.account_id;"""),
('medium', 'Какие питомцы получили минимум три лайка от активных пользователей?', """SELECT p.pet_id, p.name, count(s.swipe_id) AS likes
FROM pet AS p JOIN swipe AS s USING (pet_id)
JOIN account AS a ON a.account_id = s.account_id
WHERE s.direction = 'like' AND a.is_active
GROUP BY p.pet_id, p.name HAVING count(s.swipe_id) >= 3
ORDER BY likes DESC, p.pet_id;"""),
('hard', 'Каков рейтинг активных питомцев по лайкам внутри вида? Равное число лайков даёт одинаковое место; включить карточки без свайпов.', """WITH popularity AS (
    SELECT p.pet_id, p.name, p.species,
           count(s.swipe_id) FILTER (WHERE s.direction = 'like') AS likes
    FROM pet AS p LEFT JOIN swipe AS s USING (pet_id)
    WHERE p.is_active GROUP BY p.pet_id, p.name, p.species
)
SELECT pet_id, name, species, likes,
       rank() OVER (PARTITION BY species ORDER BY likes DESC) AS place
FROM popularity ORDER BY species, place, pet_id;"""),
('hard', 'Какие три ещё не просмотренные активные кошки рекомендовать пользователю 11? Исключить собственные карточки; сортировать по лайкам.', """WITH popularity AS (
    SELECT pet_id, count(*) FILTER (WHERE direction = 'like') AS likes
    FROM swipe GROUP BY pet_id
)
SELECT p.pet_id, p.name, coalesce(pop.likes, 0) AS likes
FROM pet AS p JOIN account AS owner ON owner.account_id = p.account_id
LEFT JOIN swipe AS seen ON seen.pet_id = p.pet_id AND seen.account_id = 11
LEFT JOIN popularity AS pop ON pop.pet_id = p.pet_id
WHERE p.is_active AND owner.is_active AND p.species = 'cat'
  AND p.account_id <> 11 AND seen.swipe_id IS NULL
ORDER BY likes DESC, p.pet_id LIMIT 3;"""),
('hard', 'Какая ближайшая запланированная встреча есть у каждого активного питомца на момент 7 апреля 2026, 00:00 UTC? Питомцев без встреч сохранить.', """SELECT p.pet_id, p.name, next_meeting.meeting_id,
       next_meeting.starts_at, next_meeting.location
FROM pet AS p
LEFT JOIN LATERAL (
    SELECT m.meeting_id, lower(m.period) AS starts_at, m.location
    FROM meeting AS m
    WHERE m.pet_id = p.pet_id AND m.status = 'scheduled'
      AND lower(m.period) >= timestamptz '2026-04-07 00:00+00'
    ORDER BY lower(m.period), m.meeting_id LIMIT 1
) AS next_meeting ON true
WHERE p.is_active ORDER BY p.pet_id;""")]

if __name__ == '__main__':
    (ROOT / 'queries').mkdir(exist_ok=True)
    for i, (level, question, sql) in enumerate(QUERIES, 1):
        (ROOT / 'queries' / f'{i:02}_{level}.sql').write_text('-- ' + question + '\n' + sql + '\n')
