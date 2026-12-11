# Получение результатов и скриншотов

В текущем окружении нет сервера или клиента PostgreSQL. Все DDL/DML и шесть файлов запросов успешно выполнены в PGlite (PostgreSQL WASM). `execution_screenshots.pdf` показывает код выбранных запросов и реальные строки их выполнения в PGlite; `pglite_results.json` хранит первые 20 строк каждого запроса. PGlite не содержит расширение `btree_gist`, поэтому расширение и ограничение непересечения броней исключены только из прогона PGlite. Для защиты на сервере PostgreSQL 15+ выполните оригинальный `03_constraints.sql` целиком и сохраните скриншоты кода и результатов.

Пример воспроизводимого текстового протокола из корня репозитория:

```bash
psql -X -v ON_ERROR_STOP=1 -P pager=off -d car_rental_kz -f queries/01_basic_queries.sql > results/query_results/01_basic_queries.txt
psql -X -v ON_ERROR_STOP=1 -P pager=off -d car_rental_kz -f queries/02_filtering.sql > results/query_results/02_filtering.txt
psql -X -v ON_ERROR_STOP=1 -P pager=off -d car_rental_kz -f queries/03_aggregation.sql > results/query_results/03_aggregation.txt
psql -X -v ON_ERROR_STOP=1 -P pager=off -d car_rental_kz -f queries/04_joins.sql > results/query_results/04_joins.txt
psql -X -v ON_ERROR_STOP=1 -P pager=off -d car_rental_kz -f queries/05_case_update_delete.sql > results/query_results/05_case_update_delete.txt
psql -X -v ON_ERROR_STOP=1 -P pager=off -d car_rental_kz -f queries/06_business_analysis.sql > results/query_results/06_business_analysis.txt
```

Скриншоты на сервере целесообразно делать в pgAdmin или `psql`, показывая SQL и строки результата в одном кадре, после чего собрать их в PDF. Ожидаемая сводка в соседнем каталоге независимо рассчитана из формул `02_insert_data.sql` и сверена с PGlite.
