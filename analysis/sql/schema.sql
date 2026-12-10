/* DentaFlow: таблицы базы данных (PostgreSQL) */

create table laboratory (
    id    serial primary key,
    name  text not null
);

create table clinic (
    id         serial primary key,
    name       text not null,
    is_one_off boolean not null default false   /* разовая клиника */
);

create table service (
    id          serial primary key,
    lab_id      int not null references laboratory(id),
    name        text not null,
    base_price  numeric(12,2) not null
);

create table clinic_price (                     /* индивидуальная цена клиники */
    clinic_id   int not null references clinic(id),
    service_id  int not null references service(id),
    price       numeric(12,2) not null,
    primary key (clinic_id, service_id)
);

create table technician (
    id        serial primary key,
    lab_id    int not null references laboratory(id),
    full_name text not null
);

create table tech_rate (                        /* ставка техника за услугу */
    technician_id int not null references technician(id),
    service_id    int not null references service(id),
    rate          numeric(12,2) not null,
    primary key (technician_id, service_id)
);

create table orders (
    id           serial primary key,
    lab_id       int not null references laboratory(id),
    clinic_id    int not null references clinic(id),
    patient_name text not null,
    source       text not null check (source in ('SCAN', 'IMPRESSION')),
    due_date     date not null,
    status       text not null default 'RECEIVED',
    created_at   timestamp not null default now()
);

create table order_item (                       /* услуги заказа, цена на момент заказа */
    order_id   int not null references orders(id),
    service_id int not null references service(id),
    qty        int not null check (qty > 0),
    unit_price numeric(12,2) not null,
    primary key (order_id, service_id)
);

create table order_cycle (                      /* 1 = первая работа, 2 и дальше = переделки */
    id            serial primary key,
    order_id      int not null references orders(id),
    cycle_no      int not null,
    rework_reason text
);

create table assignment (                       /* назначение техника на цикл */
    id            serial primary key,
    cycle_id      int not null references order_cycle(id),
    technician_id int not null references technician(id),
    done_at       timestamp
);

create table work_record (                      /* выполненная работа */
    id              serial primary key,
    cycle_id        int not null references order_cycle(id),
    technician_id   int not null references technician(id),
    done_at         timestamp not null default now(),
    approved_amount numeric(12,2)               /* оплата переделки, решает администратор */
);

create table work_item (                        /* услуги в выполненной работе, ставка на момент работы */
    work_record_id int not null references work_record(id),
    service_id     int not null references service(id),
    qty            int not null,
    rate           numeric(12,2) not null,
    primary key (work_record_id, service_id)
);

create table order_event (                      /* журнал действий */
    id         serial primary key,
    order_id   int not null references orders(id),
    created_at timestamp not null default now(),
    event_type text not null,
    old_status text,
    new_status text,
    reason     text
);
