-- Как связаться с владельцами активных кошек? Вывести карточку и email владельца.
SELECT p.pet_id, p.name, a.first_name, a.email
FROM pet AS p JOIN account AS a USING (account_id)
WHERE p.is_active AND a.is_active AND p.species = 'cat'
ORDER BY p.pet_id;
