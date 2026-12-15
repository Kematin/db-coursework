-- Сколько активных карточек у каждого пользователя, включая пользователей без карточек?
SELECT a.account_id, a.first_name, count(p.pet_id) AS active_pets
FROM account AS a
LEFT JOIN pet AS p ON p.account_id = a.account_id AND p.is_active
GROUP BY a.account_id, a.first_name
ORDER BY active_pets DESC, a.account_id;
