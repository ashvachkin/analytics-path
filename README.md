# analytics-path

Практические работы по аналитике данных. В репозитории собраны упражнения на Python, SQL и pandas с учебными данными и сохранёнными результатами.

## Учебные работы

| Блок | Что внутри | Материалы |
| --- | --- | --- |
| 0. Основы Python | Списки, словари, функции, расчёт простых показателей и проверка крайних случаев | [Упражнения](notebooks/block-00/01-basics.ipynb), [мини-проверка](notebooks/block-00/02-mini-check.ipynb), [итоговая работа](notebooks/block-00/03-final-practice.ipynb) |
| 1. SQL и СУБД | Учебная база PostgreSQL, пять мини-проверок от фильтрации до оконных функций, основы СУБД | [Скрипт «Клиника»](sql/block-01/clinic.sql), [задания и решения](sql/block-01/practice/README.md), [план по СУБД](docs/plans/dbms-basics.md) |
| 2. Python для анализа данных | Чтение CSV, фильтрация, очистка и сверка среднего, расчётный столбец | [Подготовка данных](notebooks/block-02/01-data-preparation.ipynb), [показатели по группам](notebooks/block-02/02-group-metrics.ipynb), [учебные CSV](data/block-02) |

Показатели по группам находятся в работе. Для отдельной подготовки к собеседованиям есть [план по A/B-тестам](docs/plans/ab-tests.md).

## Окружение

В PowerShell из папки проекта выполни команды:

```powershell
python -m venv .venv
.\.venv\Scripts\python.exe -m pip install pandas numpy ipykernel
```

В VS Code с расширением Jupyter открой нужный `.ipynb` и выбери Python из `.venv` как ядро. Ячейки каждого ноутбука выполняются сверху вниз. Для запуска SQL-скрипта используй пустую учебную базу PostgreSQL.
