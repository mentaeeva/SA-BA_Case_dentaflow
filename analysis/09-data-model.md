# Модель данных

[← К оглавлению](../README.md#документация)

Как будут устроены таблицы в базе данных (PostgreSQL). Прототип пока хранит данные в браузере.

```mermaid
erDiagram
    LABORATORY ||--o{ SERVICE : "услуги"
    LABORATORY ||--o{ TECHNICIAN : "техники"
    LABORATORY ||--o{ ORDERS : "получает"
    CLINIC ||--o{ ORDERS : "оформляет"
    CLINIC ||--o{ CLINIC_PRICE : "свои цены"
    SERVICE ||--o{ CLINIC_PRICE : "цена"
    TECHNICIAN ||--o{ TECH_RATE : "ставки"
    SERVICE ||--o{ TECH_RATE : "ставка"
    ORDERS ||--|{ ORDER_ITEM : "услуги заказа"
    ORDERS ||--|{ ORDER_CYCLE : "циклы"
    ORDER_CYCLE ||--o{ ASSIGNMENT : "назначения"
    TECHNICIAN ||--o{ ASSIGNMENT : "исполнитель"
    ORDER_CYCLE ||--o{ WORK_RECORD : "выполненная работа"
    TECHNICIAN ||--o{ WORK_RECORD : "выполнил"
    ORDERS ||--o{ ORDER_EVENT : "журнал"
```

## Таблицы

| Таблица | Что хранит |
|---|---|
| laboratory | Лаборатории |
| clinic | Клиники, в том числе разовые |
| service | Услуги лаборатории и базовая цена |
| clinic_price | Индивидуальная цена клиники на услугу |
| technician, tech_rate | Техники и их ставки |
| orders | Заказы |
| order_item | Услуги в заказе и цена на момент заказа |
| order_cycle | Циклы: первая работа и переделки |
| assignment | Какой техник назначен на цикл |
| work_record, work_item | Что техник выполнил и по какой ставке |
| order_event | Журнал действий |

## Главные решения

1. **Цена копируется в заказ.** Если прайс изменится, старые заказы не пересчитаются.
2. **Переделка это новый цикл, а не новый заказ.** Номер и история сохраняются.
3. **Журнал отдельно.** Текущее состояние в основных таблицах, история в order_event.

SQL: [создание таблиц](sql/schema.sql) · [запросы для отчётов](sql/queries.sql)
