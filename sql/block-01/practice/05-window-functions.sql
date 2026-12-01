-- Шаг 5. Оконные функции (OVER)
-- PostgreSQL. Учебная база: ../clinic.sql.

-- Мини-проверка №5

-- 1. Все визиты и сколько всего визитов у этого пациента, без GROUP BY
SELECT id, patient_id, visit_date,
       COUNT(*) OVER (PARTITION BY patient_id) AS patient_visits
FROM visits;

-- 2. Врачи по числу завершённых визитов и место, ничьи делят место
SELECT d.full_name,
       COUNT(*) AS visits,
       DENSE_RANK() OVER (ORDER BY COUNT(*) DESC) AS place
FROM doctors d
JOIN visits v ON d.id = v.doctor_id
WHERE v.status = 'done'
GROUP BY d.id
ORDER BY place;

-- 3. Последний завершённый визит каждого пациента
WITH visit_dates AS (
    SELECT p.full_name, v.visit_date, v.diagnosis_code,
           ROW_NUMBER() OVER (PARTITION BY patient_id ORDER BY visit_date DESC) AS rn
    FROM visits v
    JOIN patients p ON p.id = v.patient_id
    WHERE status = 'done'
)
SELECT full_name, visit_date, diagnosis_code
FROM visit_dates
WHERE rn = 1;

-- 4. Завершённые визиты, где с предыдущего завершённого прошло больше 30 дней
WITH done_visits AS (
    SELECT v.id, p.full_name, v.visit_date,
           LAG(visit_date) OVER (PARTITION BY p.id ORDER BY v.visit_date) AS prev_visit
    FROM visits v
    JOIN patients p ON v.patient_id = p.id
    WHERE v.status = 'done'
)
SELECT id, full_name, visit_date, prev_visit,
       visit_date - prev_visit AS days_gap
FROM done_visits
WHERE visit_date - prev_visit > 30;

-- 5. Выручка по месяцам и разница с прошлым месяцем
SELECT DATE_TRUNC('month', visit_date)::date AS month,
       SUM(cost) AS revenue,
       LAG(SUM(cost)) OVER (ORDER BY DATE_TRUNC('month', visit_date)::date) AS prev_revenue,
       SUM(cost) - LAG(SUM(cost)) OVER (ORDER BY DATE_TRUNC('month', visit_date)::date) AS diff
FROM visits
WHERE status = 'done'
GROUP BY DATE_TRUNC('month', visit_date)::date
ORDER BY month;

-- 6. Самый дорогой завершённый визит в каждом отделении, с ничьими
WITH t AS (
    SELECT d.department, v.id, v.cost,
           DENSE_RANK() OVER (PARTITION BY d.department ORDER BY v.cost DESC NULLS LAST) AS r
    FROM visits v
    JOIN doctors d ON d.id = v.doctor_id
    WHERE v.status = 'done'
)
SELECT * FROM t WHERE r = 1;

-- 7. Доля каждого врача в общей выручке, % с 1 знаком
WITH profit AS (
    SELECT d.full_name, SUM(v.cost) AS total
    FROM doctors d
    JOIN visits v ON v.doctor_id = d.id
    WHERE v.status = 'done'
    GROUP BY d.id
)
SELECT full_name, total,
       SUM(total) OVER () AS all_total,
       ROUND(100.0 * total / SUM(total) OVER (), 1) AS perc
FROM profit;
