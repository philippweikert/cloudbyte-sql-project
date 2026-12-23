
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