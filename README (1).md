# Car Rental Management System — CASE 09

Учебный проект PostgreSQL для сети проката автомобилей в Казахстане. Все тарифы, платежи, штрафы и расходы указаны в **KZT**. Данные синтетические; имена, контакты и номера полисов не относятся к реальным людям или договорам.

## Быстрый запуск

Требуется PostgreSQL 15+ и `psql`. Создайте пустую базу с UTF-8, затем выполните файлы по порядку:

```bash
createdb -E UTF8 car_rental_kz
psql -v ON_ERROR_STOP=1 -d car_rental_kz -f database/01_create_tables.sql
psql -v ON_ERROR_STOP=1 -d car_rental_kz -f database/02_insert_data.sql
psql -v ON_ERROR_STOP=1 -d car_rental_kz -f database/03_constraints.sql
psql -v ON_ERROR_STOP=1 -d car_rental_kz -f queries/06_business_analysis.sql
```

`03_constraints.sql` устанавливает расширение `btree_gist` для запрета пересекающихся броней одной машины. Для `CREATE EXTENSION` могут понадобиться права владельца базы или администратора. Даты броней хранятся как локальное время филиала; денежные значения — `numeric`, без двоичных ошибок округления.

## Состав

- [Краткое описание](docs/project_brief.md), [словарь данных и связи](docs/database_documentation.md), [ERD](docs/erd.png)
- [DDL](database/01_create_tables.sql), [тестовые данные](database/02_insert_data.sql), [дополнительные ограничения](database/03_constraints.sql)
- [Базовые](queries/01_basic_queries.sql), [фильтрация](queries/02_filtering.sql), [агрегаты](queries/03_aggregation.sql), [JOIN](queries/04_joins.sql), [CASE и DML/DDL](queries/05_case_update_delete.sql), [бизнес-аналитика](queries/06_business_analysis.sql)
- [Итоговый отчёт](docs/final_report.pdf), [презентация](presentation/final_presentation.pdf), [сводка](results/analysis_summary.md)

## Объём данных

15 таблиц: 12 филиалов, 180 клиентов, 12 марок, 30 моделей, 10 категорий, 48 сотрудников, 72 автомобиля, 600 аренд, 1200 позиций начислений, 720 назначений сотрудников, 500 платежей, 120 полисов, 90 ТО, 70 ремонтов и 45 штрафов. Повторный запуск загрузки делайте в новой пустой базе.

## Порядок защиты

Начните с ERD и словаря данных. Покажите запросы J01, J05, J08 с 3+ таблицами, затем A02 для сравнения `WHERE` и `HAVING`. Запросы F01–F08 демонстрируют фильтрацию, C01–C04 — `CASE`. DML/DDL в конце `05_case_update_delete.sql` выполняется только на временной копии.

В этой среде нет серверного PostgreSQL и `psql`. Схема, загрузка и все запросы выполнены в **PGlite (PostgreSQL WASM)**; `btree_gist` и зависящее от него ограничение пересечений в PGlite недоступны. Численные сводки независимо рассчитаны из формул загрузки и сверены с результатами PGlite. Каталог `results/query_results/` содержит протокол выполнения, PDF с кодом и результатами, а также инструкции для проверки на серверном PostgreSQL.
