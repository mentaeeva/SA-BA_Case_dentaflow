/* 1. Заработок техника за август (первичная работа, по ставкам на момент выполнения) */
select wr.done_at::date        as date,
       o.id                    as order_id,
       c.name                  as clinic,
       s.name                  as service,
       wi.qty,
       wi.rate,
       wi.qty * wi.rate        as amount
from work_record wr
join work_item   wi on wi.work_record_id = wr.id
join service     s  on s.id = wi.service_id
join order_cycle oc on oc.id = wr.cycle_id
join orders      o  on o.id = oc.order_id
join clinic      c  on c.id = o.clinic_id
where wr.technician_id = 1
  and oc.cycle_no = 1
  and wr.done_at >= '2026-08-01' and wr.done_at < '2026-09-01'
order by wr.done_at;


/* 2. Сумма по клиникам за период по ценам из заказов */
select c.name                        as clinic,
       count(distinct o.id)          as orders,
       sum(oi.qty * oi.unit_price)   as total
from orders o
join clinic     c  on c.id = o.clinic_id
join order_item oi on oi.order_id = o.id
where o.lab_id = 1
  and o.status = 'DELIVERED'
  and o.created_at >= '2026-08-01' and o.created_at < '2026-09-01'
group by c.name
order by total desc;


/* 3. Причины переделок */
select oc.rework_reason as reason,
       count(*)         as reworks
from order_cycle oc
join orders o on o.id = oc.order_id
where o.lab_id = 1
  and oc.cycle_no > 1
group by oc.rework_reason
order by reworks desc;


/* 4. Просроченные заказы */
select o.id, c.name as clinic, o.patient_name, o.due_date, o.status
from orders o
join clinic c on c.id = o.clinic_id
where o.lab_id = 1
  and o.status in ('RECEIVED', 'IN_PROGRESS')
  and o.due_date < current_date
order by o.due_date;
