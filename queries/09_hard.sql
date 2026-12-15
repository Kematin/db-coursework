-- Какие три ещё не просмотренные активные кошки рекомендовать пользователю 11? Исключить собственные карточки; сортировать по лайкам.
WITH popularity AS (
    SELECT pet_id, count(*) FILTER (WHERE direction = 'like') AS likes
    FROM swipe GROUP BY pet_id
)
SELECT p.pet_id, p.name, coalesce(pop.likes, 0) AS likes
FROM pet AS p JOIN account AS owner ON owner.account_id = p.account_id
LEFT JOIN swipe AS seen ON seen.pet_id = p.pet_id AND seen.account_id = 11
LEFT JOIN popularity AS pop ON pop.pet_id = p.pet_id
WHERE p.is_active AND owner.is_active AND p.species = 'cat'
  AND p.account_id <> 11 AND seen.swipe_id IS NULL
ORDER BY likes DESC, p.pet_id LIMIT 3;
