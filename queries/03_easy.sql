-- Какие виды животных представлены среди активных карточек?
SELECT DISTINCT species
FROM pet WHERE is_active
ORDER BY species;
