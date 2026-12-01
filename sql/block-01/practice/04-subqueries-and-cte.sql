-- Шаг 4. Подзапросы и CTE
-- PostgreSQL. Учебная база: ../clinic.sql.

-- Разминка

-- визиты дороже среднего через CTE
WITH cost_avg AS (
  SELECT AVG(cost) AS avg_cost FROM visits
)
SELECT id
FROM visits v
WHERE cost > (SELECT avg_cost FROM cost_avg);

-- диагнозы, которых не было у Лебедевой: NOT IN без NULL
SELECT DISTINCT diagnosis_code
FROM visits
WHERE diagnosis_code NOT IN (SELECT diagnosis_code FROM visits
                             WHERE patient_id = 6 AND diagnosis_code IS NOT NULL);

-- то же через NOT EXISTS
SELECT DISTINCT v.diagnosis_code
FROM visits v
WHERE v.diagnosis_code IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM visits x
                  WHERE x.patient_id = 6 AND x.diagnosis_code = v.diagnosis_code);

-- Мини-проверка №4

-- 1. Завершённые визиты дороже средней стоимости завершённого визита
SELECT id, cost, visit_date
FROM visits
WHERE cost > (SELECT AVG(cost) FROM visits WHERE status = 'done')
  AND status = 'done';

-- 2. Пациенты, бывавшие в кардиологии, через подзапрос
SELECT full_name
FROM patients
WHERE id IN (SELECT v.patient_id
             FROM visits v
             JOIN doctors d ON v.doctor_id = d.id
             WHERE d.department = 'Кардиология');

-- 3. Пациенты, ни разу не бывшие в кардиологии
SELECT full_name
FROM patients
WHERE id NOT IN (SELECT v.patient_id
                 FROM visits v
                 JOIN doctors d ON v.doctor_id = d.id
                 WHERE d.department = 'Кардиология');

-- 4. Среднее число визитов на пациента
WITH total_visits AS (
  SELECT patient_id, COUNT(*) AS total
  FROM visits
  GROUP BY patient_id
)
SELECT ROUND(AVG(total), 2)
FROM total_visits;

-- 5. Врачи с выручкой выше средней выручки врача
WITH doctors_profit AS (
  SELECT d.id, d.full_name, SUM(v.cost) AS sum_doc_cost
  FROM visits v
  JOIN doctors d ON v.doctor_id = d.id
  WHERE v.status = 'done'
  GROUP BY d.id, d.full_name
)
SELECT full_name, sum_doc_cost
FROM doctors_profit
WHERE sum_doc_cost > (SELECT AVG(sum_doc_cost) FROM doctors_profit);

-- 6. Новые пациенты по месяцам (когорты)
WITH first_visits AS (
  SELECT patient_id, MIN(visit_date) AS first_visit
  FROM visits
  GROUP BY patient_id
)
SELECT DATE_TRUNC('month', first_visit)::date AS month, COUNT(patient_id)
FROM first_visits
GROUP BY DATE_TRUNC('month', first_visit)
ORDER BY month;

-- 7. Визиты дороже средней стоимости своего диагноза
WITH visits_avg_cost AS (
    SELECT AVG(cost) AS avg_cost, diagnosis_code AS diag_avg
    FROM visits
    GROUP BY diagnosis_code
)
SELECT v.id, v.diagnosis_code, ROUND(avg_cost, 2), v.cost
FROM visits_avg_cost
JOIN visits v ON diag_avg = v.diagnosis_code
WHERE v.status = 'done' AND v.cost > avg_cost;

-- Пример из устной части

WITH visits_per_patient AS (
    SELECT patient_id, COUNT(*) AS total_visits
    FROM visits
    GROUP BY patient_id
)
SELECT AVG(total_visits) FROM visits_per_patient;   -- 2.22
