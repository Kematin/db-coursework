-- Какая ближайшая запланированная встреча есть у каждого активного питомца на момент 7 апреля 2026, 00:00 UTC? Питомцев без встреч сохранить.
SELECT p.pet_id, p.name, next_meeting.meeting_id,
       next_meeting.starts_at, next_meeting.location
FROM pet AS p
LEFT JOIN LATERAL (
    SELECT m.meeting_id, lower(m.period) AS starts_at, m.location
    FROM meeting AS m
    WHERE m.pet_id = p.pet_id AND m.status = 'scheduled'
      AND lower(m.period) >= timestamptz '2026-04-07 00:00+00'
    ORDER BY lower(m.period), m.meeting_id LIMIT 1
) AS next_meeting ON true
WHERE p.is_active ORDER BY p.pet_id;
