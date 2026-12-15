-- Какие активные кошки имеют известный возраст от 0 до 36 месяцев? Границы включены.
SELECT pet_id, name, age_months
FROM pet
WHERE is_active AND species = 'cat' AND age_months BETWEEN 0 AND 36
ORDER BY age_months, pet_id;
