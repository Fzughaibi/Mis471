# استعلامات SQL (النشاط 2 و 3)

> قبل أي برنامج PL/SQL نفّذ: `SET SERVEROUTPUT ON`

```sql
-- استعلام بسيط بشرط
SELECT code_cust FROM invoices WHERE code = 600;
SELECT code FROM items WHERE name = 'fine';
SELECT * FROM customers WHERE address = 'qassim' AND code > 50;
SELECT * FROM customers WHERE name LIKE 'k%';                 -- يبدأ بـ k
SELECT * FROM invoices  WHERE amount BETWEEN 100 AND 400;
SELECT * FROM invoices  WHERE code_cust IN (10, 20);
SELECT * FROM students  WHERE result IS NULL;
SELECT * FROM invoices  ORDER BY amount DESC;

-- ربط جدولين (JOIN)
SELECT c.name
FROM customers c JOIN invoices i ON i.code_cust = c.code
WHERE i.code = 600;

-- نفس الشي بالطريقة القديمة (WHERE)
SELECT c.name
FROM customers c, invoices i
WHERE c.code = i.code_cust AND i.code = 600;

-- ربط 4 جداول + DISTINCT (أسماء الزبائن اللي اشتروا fine)
SELECT DISTINCT c.name
FROM customers c
JOIN invoices i ON i.code_cust = c.code
JOIN daily d    ON d.code_inv  = i.code
JOIN items it   ON it.code     = d.code_item
WHERE it.name = 'fine';

-- شرط على التاريخ (أصناف اشتراها ali بتاريخ 2004/06/15)
SELECT it.name
FROM customers c
JOIN invoices i ON i.code_cust = c.code
JOIN daily d    ON d.code_inv  = i.code
JOIN items it   ON it.code     = d.code_item
WHERE c.name = 'ali'
  AND i.inv_date = TO_DATE('2004/06/15','YYYY/MM/DD');

-- استعلام فرعي (Subquery)
SELECT name FROM customers
WHERE code IN (SELECT code_cust FROM invoices WHERE code IN
                (SELECT code_inv FROM daily WHERE code_item =
                  (SELECT code FROM items WHERE name = 'fine')));

SELECT name FROM customers WHERE code NOT IN (SELECT code_cust FROM invoices);

-- دوال التجميع و GROUP BY / HAVING
SELECT COUNT(*), SUM(amount), AVG(amount), MAX(amount), MIN(amount) FROM invoices;
SELECT code_inv, COUNT(*) FROM daily GROUP BY code_inv HAVING COUNT(*) > 2;
SELECT c.code, c.name, SUM(i.amount)
FROM customers c JOIN invoices i ON i.code_cust = c.code
GROUP BY c.code, c.name;

-- دوال التاريخ
SELECT TO_CHAR(inv_date,'DD/MM/YYYY'), EXTRACT(YEAR FROM inv_date) FROM invoices;
SELECT SYSDATE FROM dual;
```
**تذكر:** عدد شروط الربط = عدد الجداول − 1. وأي عمود في SELECT مع دالة تجميع لازم يكون في GROUP BY.
