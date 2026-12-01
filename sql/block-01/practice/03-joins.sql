-- Шаг 3. JOIN
-- PostgreSQL. Учебная база: ../clinic.sql.

-- Разминка

-- визиты с пациентом, врачом и отделением
SELECT v.visit_date, p.full_name AS patient, d.full_name AS doctor, d.department
FROM visits v
JOIN patients p ON p.id = v.patient_id
JOIN doctors d ON d.id = v.doctor_id;

-- пациенты без визитов
SELECT p.full_name
FROM patients p
LEFT JOIN visits v ON p.id = v.patient_id
WHERE v.id IS NULL;

-- Мини-проверка №3

-- 1. Завершённые визиты: дата, пациент, врач, отделение
SELECT v.visit_date, p.full_name AS patient_name, d.full_name AS doctor_name, d.department
FROM visits v
JOIN patients p ON p.id = v.patient_id
JOIN doctors d ON d.id = v.doctor_id
WHERE v.status = 'done'
ORDER BY v.visit_date ASC;

-- 2. Выручка по отделениям
SELECT d.department, SUM(v.cost) AS total
FROM visits v
JOIN doctors d ON d.id = v.doctor_id
WHERE v.status = 'done'
GROUP BY d.department
ORDER BY total DESC;

-- 3. Каждый пациент и число его визитов, включая нули
SELECT p.id, p.full_name, COUNT(v.id) AS visit_count
FROM patients p
LEFT JOIN visits v ON v.patient_id = p.id
GROUP BY p.id, p.full_name
ORDER BY visit_count DESC;

-- 4. Пациенты, ни разу не бывшие на приёме
SELECT p.full_name
FROM patients p
LEFT JOIN visits v ON v.patient_id = p.id
WHERE v.patient_id IS NULL;

-- 5. По городам: сколько разных пациентов приходили
SELECT COALESCE(p.city, 'не указан') AS city, COUNT(DISTINCT p.id) AS patients_count
FROM patients p
JOIN visits v ON v.patient_id = p.id
GROUP BY p.city;

-- 6. Врачи, принимавшие пациентов, родившихся до 1966 года (только завершённые визиты)
SELECT DISTINCT d.full_name
FROM doctors d
JOIN visits v ON v.doctor_id = d.id
JOIN patients p ON v.patient_id = p.id
WHERE v.status = 'done' AND p.birth_date < '1966-01-01';

-- 7. Каждый пациент и сумма оплаченных завершённых визитов, 0 вместо NULL
SELECT p.id, p.full_name, COALESCE(SUM(v.cost), 0) AS total_cost
FROM patients p
LEFT JOIN visits v ON v.patient_id = p.id AND v.status = 'done'
GROUP BY p.id, p.full_name
ORDER BY total_cost DESC;
