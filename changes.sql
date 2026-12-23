
--- There have been two spelling misstakes in customers.city 'Berlin' and 'berlin'. Checked with:
select count(*) as customer_cities from customers where lower(btrim(city)) in ('berlin') and city <> 'Berlin';
--- Entered BEGIN; and ran:
update customers set city = 'Berlin' where lower(btrim(city)) in ('berlin') and city <> 'Berlin';
--- After checking again with the result of 0 I entered COMMIT;

--- Investigated for NULL values in the tables and with this query found some
select * from instances i join pricing p on i.instance_type  = p.instance_type join usage_daily ud on i.instance_id = ud.instance_id where ud.cost_eur is null;
--- Entered this formular to update the values
update usage_daily ud set cost_eur = ud.hours * p.rate_eur_hour from instances i join pricing p on p.instance_type = i.instance_type where ud.instance_id = i.instance_id and ud.cost_eur is null;

--- Investigated, that htere are negativ values in the usage_daily table. Pinpointed theme with this query
select ud.instance_id ,hours, cost_eur , count (*) from usage_daily ud where hours < 0 group by instance_id, hours, cost_eur order by instance_id ;
--- Deleted them, with this query
delete from usage_daily where cost_eur < 0;

--- Investigated if there are Clients/Companies more than onve under customers
select lower(btrim(company_name)) as companies, count(*) as rows from customers group by lower(btrim(company_name)) having count(*) > 1;
--- Took a closer look and connected it to their ids, helped me to figure out, that ids 1 and 41 are asigned to the same company
select customer_id as id, lower(btrim(company_name)) as companies from customers group by customer_id , lower(btrim(company_name)) order by company_name;
--- Checked tables, in which Customer is refered 
select 'customer' as table_name, count(*) as rows from customers where customer_id = 41 union all select 'invoices', count(*) from invoices where customer_ref = 41 union all select 'instances', count(*) from instances where customer_ref = 41;
--- Ran these commands to change the ids and delet the entry from customers
update invoices set customer_ref = 1 where customer_ref = 41; update instances set customer_ref = 1 where customer_ref = 41; delete from customers where customer_id = 41;

-- Investigated, that there are duplicates of usage_daily.usage_id with the same usage_daily_day
select instance_id, day, count(*) as rows from usage_daily ud  group by instance_id, day having count(*) > 1;
--- Used an example, to proof the point
select instance_id, day, usage_id from usage_daily ud where day = '2024-10-15' and ud.instance_id = 1001;
--- Looked for the higher usage_id
select max(usage_id) from usage_daily ud group by ud.instance_id, day having count(*) >1;
--- Deleted the higher usage_daily.usage_id with this query 
delete from usage_daily where usage_id in (select max(usage_id) from usage_daily ud group by ud.instance_id, day having count(*) >1);
