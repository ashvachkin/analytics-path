-- Шаг 1. SELECT, WHERE, ORDER BY, LIMIT, NULL
-- PostgreSQL. Учебная база: ../clinic.sql.

-- Мини-проверка №1

-- 1. Пациенты из Москвы, от старших к младшим
SELECT full_name, birth_date FROM patients
WHERE city = 'Москва'
ORDER BY birth_date ASC;

-- 2. Пациенты без города
SELECT * FROM patients
WHERE city IS NULL;

-- 3. Пациенты не из Москвы, включая без города
SELECT * FROM patients
WHERE city <> 'Москва' OR city IS NULL;

-- 4. Уникальные коды диагнозов, без пустых, по алфавиту
SELECT DISTINCT diagnosis_code FROM visits
WHERE diagnosis_code IS NOT NULL
ORDER BY diagnosis_code ASC;

-- 5. Три самых дорогих завершённых визита. При равной цене сначала более ранний визит.
SELECT id, visit_date, cost FROM visits
WHERE cost IS NOT NULL AND status = 'done'
ORDER BY cost DESC, visit_date ASC
LIMIT 3;

-- 6. Бесплатные визиты
SELECT id, patient_id, cost FROM visits
WHERE cost = 0;

-- 7. Завершённые визиты за февраль 2026 к врачам 1 или 2
SELECT * FROM visits
WHERE status = 'done'
  AND visit_date >= '2026-02-01' AND visit_date < '2026-03-01'
  AND doctor_id IN (1, 2);
