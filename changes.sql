
--- There have been two spelling misstakes in customers.city 'Berlin' and 'berlin'. Checked with:
select count(*) as customer_cities from customers where lower(btrim(city)) in ('berlin') and city <> 'Berlin';
--- Entered BEGIN; and ran:
update customers set city = 'Berlin' where lower(btrim(city)) in ('berlin') and city <> 'Berlin';
--- After checking again with the result of 0 I entered COMMIT;
