-- Какие питомцы получили минимум три лайка от активных пользователей?
SELECT p.pet_id, p.name, count(s.swipe_id) AS likes
FROM pet AS p JOIN swipe AS s USING (pet_id)
JOIN account AS a ON a.account_id = s.account_id
WHERE s.direction = 'like' AND a.is_active
GROUP BY p.pet_id, p.name HAVING count(s.swipe_id) >= 3
ORDER BY likes DESC, p.pet_id;
