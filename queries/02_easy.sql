-- Какие пять активных карточек опубликованы последними?
SELECT pet_id, name, species, created_at
FROM pet WHERE is_active
ORDER BY created_at DESC, pet_id DESC LIMIT 5;
