# CloudByte handover

The eleven tables of `cloudbyte`, one heading each, in the order `schema.sql` declares them: every column, what it holds, and the query that proved it. I hold half A, and map the three tables both halves share and my own four; the other half's four carry their heading and one line that names their half.

## staff

*12 rows.*

| column | what it holds | the query that proved it |
|---|---|---|
| username | it holds the 12 employees of cloudbyte | select count(username) from staff s; |
| department | it holds the 12 rows, with 3 different departments | select department, count(*) from staff s group by department; |
| started_on | the days on whitch the employees started | select username, started_on from staff s group by username; |

## customers

*43 rows.*

| column | what it holds | the query that proved it |
|---|---|---|
| customer_id | the 43 ids of the customers | select count(customer_id) from customers c; |
| company_name | the 43 company names of the customers | select count(company_name) from customers c; |
| city | the 43 citys of the customers | select count(city) from customers c; |
| country | the 43 countrys of the customers | select count(country) from customers c; |
| signed_on | the 43 singing dates of the customers | select count(signed_on) from customers c; |
| plan | the 43 plans the customers are on | select count(plan) from customers c; |
| status | the 43 status of the customers | select count(status) from customers c; |
| contact_1_email | holds 41 existing entries | select count(*) filter(where contact_1_email <> '') as has_an_entry_1 from customers c; | 
| contact_2_email | holds 29 existing entries | select count(*) filter(where contact_2_email <> '') as has_an_entry_2 from customers c; | 
| contact_3_email | holds 2 existing entries | select count(*) filter(where contact_3_email <> '') as has_an_entry_3 from customers c; | 

## pricing

*5 rows.*

| column | what it holds | the query that proved it |
|---|---|---|
| instance_type | the 5 instance types offered | select count(instance_type) from pricing p; |
| rate_eur_hour | the 5 rates per instance type | select count(rate_eur_hour) from pricing p; |

## instances

*404 rows.*

| column | what it holds | the query that proved it |
|---|---|---|
| instance_id | the id of the 404 instances | select count(instance_id) from instances i; |
| cusomers_ref | the customer ref of the 404 instances | select count(cusomers_ref) from instances i; |
| region | the regions of the 404 instances | select count(region) from instances i; |
| instance_type | the instance type of the 404 instances | select count(instance_type) from instances i; |
| launched_on | the date when each of the 404 instances started| select count(launched_on) from instances i; |
| terminated_om | the date when a instance has been terminated, mostly empty | select terminated_on from instances i; |

## usage_daily

*180660 rows.*

| column | what it holds | the query that proved it |
|---|---|---|
| usage_id | the id for each use of an instance | select count(usage_id) from usage_daily ud; |
| instance_id | the id of the used instance | select count(instance_id) from usage_daily ud; |
| day | the date of the use | select min(day), max(day), count(day) from usage_daily ud; |
| hours | the time the instance was used in hours | select hours, count(hours) from usage_daily ud group by hours order by hours; |
| cost_eur | the cost of every use in euro | select ud.cost_eur, count(ud.cost_eur) from usage_daily ud group by cost_eur order by cost_eur; |

There seens to be a missing row. I checked with select to_char(day, 'YYYY-MM') as month, count(*) as usage
from usage_daily ud group by day order by day; and extended it, after I checked the result with where day between date '2025-06-01' and date '2025-08-31'

## invoices

*854 rows.*

| column | what it holds | the query that proved it |
|---|---|---|
| invoice_id | the id of the invoices | select count(invoice_id) from invoices i; |
| customer_ref | the reference to the customer | select customer_ref, count(.customer_ref) from invoices group by customer_ref order_by customer_ref; |
| period_month | the billing month | select min(period_month), max(period_month), count(period_month) from invoices i; |
| issued_on | the day, on which the bill was issued | select min(period_month), max(period_month), count(period_month) from invoices i; |
| status | the status of the bill (paid, open, overdue) | select status, count(status) from invoices i group by status; |
| total_eur | the total bill to pay per period | select total_eur, count(total_eur) from invoices i group by total_eur; |

## invoice_lines

*3811 rows.*

| column | what it holds | the query that proved it |
|---|---|---|
| line_id | the id of the bill line | select count(line_id) from invoice_lines il; |
| invoice_id | the id of the invoices | select count(invoice_id) from invoice_lines il; |
| line_desc | a description what is billed | select line_desc, count(line_desc) from invoices_lines il group by line_desc order by line_desc; |
| qty | the total amount of time the instance was billed | select min(qty), max(qty), count(*) from invoice_lines il; |
| trn_amt_3 | not completly poven, ordered after id and gave me a span of values per id | select invoice_id, min(trn_amt_3)as cost_min, max(trn_amt_3) as cost_max, count(*) from invoice_lines il group by il.invoice_id order by invoice_id; |
| vat_rate| what vat was added | select vat_rate, count(vat_rate) from invoices_lines il group by vat_rate; |

## contacts

*Half B's table: the other side maps it.*

## tickets

*Half B's table: the other side maps it.*

## ticket_notes

*Half B's table: the other side maps it.*

## portal_hits

*Half B's table: the other side maps it.*


## Relationships

| relationship | rows with no match | the query that counted them |
|---|---|---|
| instances.customer_ref → customers.customer_id | 6 | select count(*) as counted_values from instances i left join customers c on c.customer_id = i.customer_ref where c.customer_id is null; |
| invoices.customer_ref → customers.customer_id | 0 | select count(*) as counted_values from invoices i left join customers c on c.customer_id = i.customer_ref where c.customer_id is null; |
| usage_daily.instance_id → instances.instance_id | 0 | select count(*) as counted_values from usage_daily ud left join instances i on ud.instance_id = i.instance_id where ud.usage_id is null; |
| invoice_lines.invoice_id → invoices.invoice_id | 0 | select count(*) as counted_values from invoice_lines il left join invoices i on il.invoice_id = i.invoice_id where il.invoice_id is null; |

As shown above, there are 6 rows which are not matching inbetween instances.customer_ref → customers.customer_id. After trying to assign a foreign key to customers with:
```sql 
alter table instances add constraint fk_customer_number foreign key (customer_ref) references customers (customer_id);
```
This output appears:
```text
SQL Error [23503]: ERROR: insert or update on table "instances" violates foreign key constraint "fk_customer_number"
  Detail: Key (customer_ref)=(44) is not present in table "customers".
```
The conclusion is, that 6 values are missing in customers.

## Corrections

| Fault | Finding query | Count | Check result |
|---|---|---|---|
| Berlin was written two differnt ways | select count(*) as customer_cities from customers where lower(btrim(city)) in ('berlin') and city <> 'Berlin'; | 2 | 0 |
| Null Values in usage_daily.cost.eur | select * from instances i join pricing p on i.instance_type  = p.instance_type join usage_daily ud on i.instance_id = ud.instance_id where ud.cost_eur is null; | 2991 | 0 | 
| There have been negative values in usage_daily | select ud.instance_id ,hours, cost_eur , count (*) from usage_daily ud where hours < 0 group by instance_id, hours, cost_eur order by instance_id; | 12 | 0 |
| Acme GmbH was listed twice as customer, (email: anke@acmegmbh.example)| select customer_id as id, lower(btrim(company_name)) as companies from customers group by customer_id , lower(btrim(company_name)) order by company_name; | 2 | 1 | 
| Doubled usage_daily.usage_id | select instance_id, day, count(\*) as rows from usage_daily ud  group by instance_id, day having count(*) > 1; | 186 | 0 |