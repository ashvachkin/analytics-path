-- Шаг 2. Агрегация: COUNT, SUM, AVG, GROUP BY, HAVING
-- PostgreSQL. Учебная база: ../clinic.sql.

-- Разминка

-- сколько всего пациентов (одна строка)
SELECT COUNT(*) FROM patients;

-- первая и последняя дата визита
SELECT MIN(visit_date) AS first_visit, MAX(visit_date) AS last_visit FROM visits;

-- отделения, где больше одного врача
SELECT department, COUNT(*) FROM doctors
GROUP BY department
HAVING COUNT(*) > 1;

-- Мини-проверка №2

-- 1. Всего визитов, с выставленной стоимостью, уникальных пациентов
SELECT COUNT(*) AS total_visits,
       COUNT(cost) AS with_cost,
       COUNT(DISTINCT patient_id) AS unique_patients
FROM visits;

-- Дополнительная проверка к заданию 1.
SELECT COUNT(*) FROM visits WHERE cost = 0;

-- 2. Число визитов по статусам
SELECT status, COUNT(*) FROM visits
GROUP BY status;

-- 3. По каждому врачу: завершённые визиты и выручка, по убыванию выручки
SELECT doctor_id, COUNT(*) AS done_visits, SUM(cost) AS total_cost
FROM visits
WHERE status = 'done'
GROUP BY doctor_id
ORDER BY total_cost DESC;

-- 4. Средняя стоимость завершённого визита по диагнозам, по алфавиту
SELECT diagnosis_code, ROUND(AVG(cost), 2) AS avg_cost
FROM visits
WHERE status = 'done'
GROUP BY diagnosis_code
ORDER BY diagnosis_code ASC;

-- Дополнительная проверка к заданию 4.
SELECT ROUND(AVG(COALESCE(cost, 0)), 2)
FROM visits
WHERE diagnosis_code = 'G43' AND status = 'done';

-- 5. Пациенты с 3 и более визитами
SELECT patient_id, COUNT(*) AS total
FROM visits
GROUP BY patient_id
HAVING COUNT(*) >= 3;

-- 6. Диагнозы с выручкой за 1-й квартал больше 5000
SELECT diagnosis_code, SUM(cost) AS total_cost
FROM visits
WHERE visit_date >= '2026-01-01' AND visit_date < '2026-04-01'
  AND status = 'done'
GROUP BY diagnosis_code
HAVING SUM(cost) > 5000;

-- 7. Визиты по месяцам
SELECT DATE_TRUNC('month', visit_date)::date AS month, COUNT(*)
FROM visits
GROUP BY DATE_TRUNC('month', visit_date)
ORDER BY month ASC;

-- Практика GROUP BY

-- По каждому врачу: число визитов в каждом статусе
SELECT doctor_id, status, COUNT(*)
FROM visits
GROUP BY doctor_id, status;
