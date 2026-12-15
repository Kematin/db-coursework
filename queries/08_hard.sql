-- Каков рейтинг активных питомцев по лайкам внутри вида? Равное число лайков даёт одинаковое место; включить карточки без свайпов.
WITH popularity AS (
    SELECT p.pet_id, p.name, p.species,
           count(s.swipe_id) FILTER (WHERE s.direction = 'like') AS likes
    FROM pet AS p LEFT JOIN swipe AS s USING (pet_id)
    WHERE p.is_active GROUP BY p.pet_id, p.name, p.species
)
SELECT pet_id, name, species, likes,
       rank() OVER (PARTITION BY species ORDER BY likes DESC) AS place
FROM popularity ORDER BY species, place, pet_id;
