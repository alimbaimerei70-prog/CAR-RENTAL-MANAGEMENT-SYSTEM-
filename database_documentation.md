# Документация базы данных

## Платформа и нормализация

PostgreSQL 15+, кодировка UTF-8. Схема содержит 15 таблиц и соответствует 3NF: марки, модели и категории вынесены в справочники; клиент, машина и филиалы не дублируются в аренде; позиции начислений и платежи хранятся отдельно. `rental_employees` — нормализованная связь M:M аренда ↔ сотрудник с ролью участия. Все денежные поля имеют суффикс `_kzt` и тип `numeric`.

## Словарь таблиц

| Таблица | PK | Основные FK | Назначение |
|---|---|---|---|
| branches | branch_id | — | Филиалы и города РК |
| customers | customer_id | — | Клиенты и водительские удостоверения |
| car_brands | brand_id | — | Марки |
| car_categories | category_id | — | Классы и базовые тарифы |
| car_models | model_id | brand_id, category_id | Модель и характеристики |
| employees | employee_id | branch_id | Работники филиалов |
| cars | car_id | model_id, branch_id | Экземпляры автопарка |
| rentals | rental_id | customer_id, car_id, pickup_branch_id, return_branch_id | Бронь и фактический возврат |
| rental_details | detail_id | rental_id | Строки начислений |
| rental_employees | rental_id + employee_id + assignment_role | rental_id, employee_id | Назначения на бронь и осмотр |
| payments | payment_id | rental_id | Денежные операции |
| insurance | insurance_id | rental_id + car_id | Полисы аренды |
| maintenance | maintenance_id | car_id, employee_id | Плановое ТО |
| repairs | repair_id | car_id, rental_id, inspected_by | Дефекты и ремонт |
| fines | fine_id | rental_id | Штрафы |

## Ключевые зависимости и правила

- `car_brands` 1:M `car_models`; `car_categories` 1:M `car_models`; `car_models` 1:M `cars`.
- `branches` 1:M `cars` и `employees`; `customers` 1:M `rentals`; `cars` 1:M `rentals` во времени.
- `rentals` 1:M `rental_details`, `payments`, `insurance`, `fines`; `cars` 1:M `maintenance`, `repairs`.
- `rentals` M:M `employees` через `rental_employees`.
- `rentals_no_car_overlap` запрещает пересечение активных, завершённых и забронированных интервалов одной машины. Отменённые брони исключены.
- Составной FK `insurance(rental_id,car_id)` гарантирует, что полис прикреплён к машине именно этой аренды.
- `status='completed'` требует `actual_return_at`; стоимость ремонта не может быть меньше выставленной клиенту суммы.
- Статусы, положительные суммы, даты, уникальные VIN, госномер, email, номер удостоверения и транзакция проверяются ограничениями.

## Единицы и допущения

`start_at`/`end_at` — локальное время обслуживания; для учебных данных используется единое время сети. `booked_at` и `paid_at` — `timestamptz`. Занятость в BA01 делится на календарные дни заданного окна и использует плановый конец аренды. Синтетические платежи не включают возвращаемый депозит. Полисы примера исторические и имеют статус `expired`.

## Проверка объёма

```sql
SELECT 'customers' AS table_name, count(*) FROM customers
UNION ALL SELECT 'rentals', count(*) FROM rentals
UNION ALL SELECT 'rental_details', count(*) FROM rental_details
UNION ALL SELECT 'payments', count(*) FROM payments
UNION ALL SELECT 'maintenance', count(*) FROM maintenance
UNION ALL SELECT 'repairs', count(*) FROM repairs;
```

Ожидаемые значения: 180, 600, 1200, 500, 90, 70 соответственно.
