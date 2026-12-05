# نماذج الإجابة والتصحيح – نما 471 (الأنشطة 1 إلى 8)

> كل البرامج على Oracle. قبل أي برنامج PL/SQL: `SET SERVEROUTPUT ON`
> النواتج المكتوبة (✅ الناتج المتوقع) محسوبة على البيانات الأصلية في الدليل، فقارن ناتجك فيها.

---

# إجابات النموذج الأول

### س1
```sql
CREATE TABLE customers (
  code    NUMBER(4) NOT NULL,
  name    VARCHAR2(30),
  address VARCHAR2(30),
  CONSTRAINT pk_customers PRIMARY KEY (code)
);

CREATE TABLE invoices (
  code      NUMBER(4) NOT NULL,
  inv_date  DATE,
  amount    NUMBER(6,2),
  code_cust NUMBER(4) NOT NULL,
  CONSTRAINT pk_invoices PRIMARY KEY (code),
  CONSTRAINT fk_inv_cust FOREIGN KEY (code_cust) REFERENCES customers (code)
);

INSERT INTO customers VALUES (10, 'khalid', 'buraydah');
INSERT INTO customers VALUES (20, 'ali', 'riadh');
INSERT INTO invoices VALUES (600, TO_DATE('15/06/2004','DD/MM/YYYY'), 112,   20);
INSERT INTO invoices VALUES (200, TO_DATE('20/08/2010','DD/MM/YYYY'), 312.5, 10);
COMMIT;
```
**نقاط التصحيح:** لازم تنشئ `customers` قبل `invoices` (لأن الـ FK يشير لها)، وتدخل الزبائن قبل الفواتير. التاريخ دايمًا بـ `TO_DATE` عشان ما يعتمد على إعدادات الجهاز.

### س2
```sql
-- أ
SELECT c.name
FROM customers c JOIN invoices i ON i.code_cust = c.code
WHERE i.code = 700;
-- ب
SELECT it.name
FROM items it JOIN daily d ON d.code_item = it.code
WHERE d.code_inv = 500;
-- ج
SELECT d.code_inv
FROM daily d JOIN items it ON it.code = d.code_item
WHERE it.name = 'meat';
-- د
SELECT DISTINCT c.name
FROM customers c
JOIN invoices i ON i.code_cust = c.code
JOIN daily d    ON d.code_inv  = i.code
JOIN items it   ON it.code     = d.code_item
WHERE it.name = 'meat';
```
✅ أ) `samear`   ب) `meat, fish, sardean`   ج) `500, 700, 800`   د) `samear, belal`

**صيغة بديلة (Join قديم بالـ WHERE) مقبولة:**
```sql
SELECT DISTINCT c.name
FROM customers c, invoices i, daily d, items it
WHERE c.code = i.code_cust AND i.code = d.code_inv
  AND d.code_item = it.code AND it.name = 'meat';
```
**وبالاستعلامات الفرعية (Subquery):**
```sql
SELECT name FROM customers WHERE code IN
 (SELECT code_cust FROM invoices WHERE code IN
   (SELECT code_inv FROM daily WHERE code_item =
     (SELECT code FROM items WHERE name = 'meat')));
```

### س3
```sql
-- أ
DECLARE
  v_code  INTEGER;
  v_city  VARCHAR2(25);
  v_today DATE := SYSDATE;
  v_vat   CONSTANT NUMBER := 0.15;
  v_price items.unit_price%TYPE;
  v_inv   invoices%ROWTYPE;
BEGIN
  NULL;
END;
/
-- ب
DECLARE
  v_id   NUMBER(6)    := 5501;
  v_name VARCHAR2(30) := 'Fahad Saleh';
  v_hire DATE         := TO_DATE('01/09/2020','DD/MM/YYYY');
BEGIN
  DBMS_OUTPUT.PUT_LINE('Employee ID: '   || v_id);
  DBMS_OUTPUT.PUT_LINE('Employee Name: ' || v_name);
  DBMS_OUTPUT.PUT_LINE('Hire Date: '     || TO_CHAR(v_hire,'DD/MM/YYYY'));
END;
/
```
**نقاط التصحيح:** الـ CONSTANT لازم تعطيه قيمة وقت التعريف. `%TYPE` لعمود واحد، و `%ROWTYPE` لسجل كامل. البلوك الفاضي لازم فيه `NULL;` وإلا يطلع خطأ.

### س4
```sql
DECLARE
  v_id   students.id%TYPE := &student_id;
  v_mark students.mark%TYPE;
BEGIN
  SELECT mark INTO v_mark FROM students WHERE id = v_id;
  IF v_mark >= 60 THEN
    UPDATE students SET result = 'pass' WHERE id = v_id;
  ELSE
    UPDATE students SET result = 'fail' WHERE id = v_id;
  END IF;
  COMMIT;
END;
/
SELECT * FROM students;
```
✅ مثال: إدخال 25 (belal 55) يعطي `fail`، وإدخال 24 (hani 65) يعطي `pass`.

### س5
```sql
DECLARE
  v_id students.id%TYPE := &student_id;
  v_s  students%ROWTYPE;
BEGIN
  SELECT * INTO v_s FROM students WHERE id = v_id;
  DBMS_OUTPUT.PUT_LINE('ID: '   || v_s.id);
  DBMS_OUTPUT.PUT_LINE('Name: ' || v_s.name);
  DBMS_OUTPUT.PUT_LINE('Mark: ' || v_s.mark);
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    DBMS_OUTPUT.PUT_LINE('error: Student number not exist');
END;
/
```
✅ إدخال 22 يطبع `ID: 22 / Name: ali / Mark: 85`. وإدخال 99 يطبع `error: Student number not exist`.

### س6
```sql
-- أ) WHILE
DECLARE
  n NUMBER := &n;
  i NUMBER := 1;
  s NUMBER := 0;
BEGIN
  WHILE i <= n LOOP
    s := s + i;
    i := i + 1;
  END LOOP;
  DBMS_OUTPUT.PUT_LINE('Sum = ' || s);
END;
/
-- ب) FOR
CREATE TABLE t1 (s_number NUMBER(3), s_name VARCHAR2(30));

BEGIN
  FOR i IN 1 .. 5 LOOP
    INSERT INTO t1 VALUES (i, 'student' || i);
  END LOOP;
  COMMIT;
END;
/
SELECT * FROM t1;
```
✅ n = 10 يعطي `Sum = 55`، و n = 100 يعطي `5050`. وجدول t1 فيه 5 سجلات من (1, student1) إلى (5, student5).
**ملاحظة:** متغير العداد في `FOR` ما تعرّفه في DECLARE، ولا تقدر تغيّر قيمته داخل الحلقة.

### س7
```sql
DECLARE
  CURSOR c_st IS SELECT id, name, mark FROM students;
  v_id   students.id%TYPE;
  v_name students.name%TYPE;
  v_mark students.mark%TYPE;
BEGIN
  OPEN c_st;
  LOOP
    FETCH c_st INTO v_id, v_name, v_mark;
    EXIT WHEN c_st%NOTFOUND;
    IF v_mark >= 60 THEN
      UPDATE students SET result = 'pass' WHERE id = v_id;
    ELSE
      UPDATE students SET result = 'fail' WHERE id = v_id;
    END IF;
    DBMS_OUTPUT.PUT_LINE(v_id || ' ' || v_name || ' ' || v_mark);
  END LOOP;
  CLOSE c_st;
  COMMIT;
END;
/
```
✅ الكل `pass` ما عدا belal (55) و rami (48) يكونون `fail`.
**نقاط التصحيح:** الترتيب لازم يكون OPEN ثم FETCH ثم `EXIT WHEN` **مباشرة بعد FETCH** ثم المعالجة، وفي النهاية CLOSE. وعدد المتغيرات في `INTO` ونوعها لازم يطابق أعمدة الـ SELECT.

### س8
```sql
DECLARE
  CURSOR c_t IS SELECT code, salary FROM teachers FOR UPDATE;
  v_inc teachers.increase%TYPE;
BEGIN
  FOR t IN c_t LOOP
    IF t.salary < 6000 THEN
      v_inc := 500;
    ELSIF t.salary < 8000 THEN
      v_inc := 300;
    ELSE
      v_inc := 200;
    END IF;
    UPDATE teachers
       SET increase = v_inc,
           salary   = salary + v_inc
     WHERE CURRENT OF c_t;
  END LOOP;
  COMMIT;
END;
/
SELECT * FROM teachers;
```
✅ الناتج:

| code | name | salary قبل | increase | salary بعد |
|---|---|---|---|---|
| 21 | khalid | 5900 | 500 | 6400 |
| 22 | ali | 6200 | 300 | 6500 |
| 23 | sami | 7000 | 300 | 7300 |
| 24 | hani | 8500 | 200 | 8700 |
| 25 | belal | 7900 | 300 | 8200 |
| 26 | rami | 4800 | 500 | 5300 |
| 27 | rajab | 6500 | 300 | 6800 |

**بديل بدون FOR UPDATE:** تكتب `WHERE code = t.code` بدل `WHERE CURRENT OF c_t`، وهذا الحل مقبول بعد.

---

# إجابات النموذج الثاني

### س1
```sql
CREATE TABLE items (
  code       NUMBER(4) NOT NULL,
  name       VARCHAR2(30),
  quantity   NUMBER(4),
  unit_price NUMBER(6,2),
  CONSTRAINT pk_items PRIMARY KEY (code)
);

CREATE TABLE daily (
  code_inv  NUMBER(4) NOT NULL,
  code_item NUMBER(4) NOT NULL,
  quantity  NUMBER(4),
  CONSTRAINT pk_daily PRIMARY KEY (code_inv, code_item),
  CONSTRAINT fk_daily_item FOREIGN KEY (code_item) REFERENCES items (code)
);

ALTER TABLE daily
  ADD CONSTRAINT fk_daily_inv FOREIGN KEY (code_inv) REFERENCES invoices (code);

INSERT INTO items VALUES (1, 'fine',  6,  12.5);
INSERT INTO items VALUES (2, 'sugar', 20, 22.5);
INSERT INTO daily (code_inv, code_item) VALUES (600, 1);
INSERT INTO daily (code_inv, code_item) VALUES (600, 2);
COMMIT;
```
**نقاط التصحيح:** المفتاح المركب يتكتب كقيد على مستوى الجدول `PRIMARY KEY (a, b)`، وما ينفع تكتب كلمة PRIMARY KEY جنب كل عمود. ولاحظ إن الفاتورة 600 لازم تكون موجودة في invoices قبل ما تضيفها في daily. وجدول daily ما فيه quantity في البيانات، فحدد الأعمدة في INSERT.

### س2
```sql
-- أ
SELECT code FROM items WHERE name = 'tomatoes';
-- ب
SELECT DISTINCT i.code_cust
FROM invoices i
JOIN daily d  ON d.code_inv = i.code
JOIN items it ON it.code = d.code_item
WHERE it.name = 'tomatoes';
-- ج
SELECT DISTINCT c.name
FROM customers c
JOIN invoices i ON i.code_cust = c.code
JOIN daily d    ON d.code_inv  = i.code
JOIN items it   ON it.code     = d.code_item
WHERE it.name = 'tomatoes';
-- د
SELECT DISTINCT it.name
FROM customers c
JOIN invoices i ON i.code_cust = c.code
JOIN daily d    ON d.code_inv  = i.code
JOIN items it   ON it.code     = d.code_item
WHERE c.name = 'samear';
-- هـ
SELECT i.code
FROM invoices i JOIN customers c ON c.code = i.code_cust
WHERE c.address = 'qassim';
```
✅ أ) `9`   ب) `50, 80, 90`   ج) `khalid, belal, majdi`   د) `meat, fish, sardean` (اشتراها من الفاتورتين 500 و 700، ولهذا DISTINCT مهم)   هـ) `1000, 500, 700, 800, 900`

### س3
```sql
-- أ
DECLARE
  v_c customers%ROWTYPE;
BEGIN
  SELECT * INTO v_c FROM customers WHERE code = &cust_code;
  DBMS_OUTPUT.PUT_LINE('Name: '    || v_c.name);
  DBMS_OUTPUT.PUT_LINE('Address: ' || v_c.address);
END;
/
-- ب
DECLARE
  v_num  NUMBER(9)    := &student_number;
  v_name VARCHAR2(30) := '&student_name';
  v_date DATE         := TO_DATE('&birth_date','DD/MM/YYYY');
BEGIN
  DBMS_OUTPUT.PUT_LINE('Student Number: ' || v_num);
  DBMS_OUTPUT.PUT_LINE('Student Name: '   || v_name);
  DBMS_OUTPUT.PUT_LINE('Birth Date: '     || TO_CHAR(v_date,'DD/MM/YYYY'));
END;
/
```
✅ أ) إدخال 60 يطبع `Name: samear / Address: qassim`.
**نقطة مهمة:** المتغير النصي لازم يكون بين علامتي تنصيص `'&student_name'`، والرقم بدونها.

### س4
```sql
DECLARE
  v_id     students.id%TYPE := &student_id;
  v_mark   students.mark%TYPE;
  v_result students.result%TYPE;
BEGIN
  SELECT mark INTO v_mark FROM students WHERE id = v_id;

  CASE
    WHEN v_mark >= 90 THEN v_result := 'Excellent';
    WHEN v_mark >= 80 THEN v_result := 'Very Good';
    WHEN v_mark >= 70 THEN v_result := 'Good';
    WHEN v_mark >= 60 THEN v_result := 'Medium';
    ELSE                   v_result := 'Fail';
  END CASE;

  UPDATE students SET result = v_result WHERE id = v_id;
  COMMIT;
END;
/
```
**صيغة ثانية (CASE كتعبير Expression):**
```sql
v_result := CASE
              WHEN v_mark >= 90 THEN 'Excellent'
              WHEN v_mark >= 80 THEN 'Very Good'
              WHEN v_mark >= 70 THEN 'Good'
              WHEN v_mark >= 60 THEN 'Medium'
              ELSE 'Fail'
            END;          -- هنا END بس، مو END CASE
```
✅ 21 و 27 و 28 تعطي Excellent، و 22 تعطي Very Good، و 23 تعطي Good، و 24 تعطي Medium، و 25 و 26 تعطي Fail.
**الفرق المهم:** CASE كجملة (statement) تنتهي بـ `END CASE;` وكل فرع فيه جملة كاملة بفاصلة منقوطة. أما CASE كتعبير فتنتهي بـ `END` وترجع قيمة.

### س5
```sql
DECLARE
  v_name students.name%TYPE := '&student_name';
  v_s    students%ROWTYPE;
BEGIN
  SELECT * INTO v_s FROM students WHERE name = v_name;
  DBMS_OUTPUT.PUT_LINE(v_s.id || ' ' || v_s.name || ' ' || v_s.mark);
EXCEPTION
  WHEN TOO_MANY_ROWS THEN
    DBMS_OUTPUT.PUT_LINE('error: too many data found');
  WHEN NO_DATA_FOUND THEN
    DBMS_OUTPUT.PUT_LINE('error: Student name not exist');
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('unexpected error: ' || SQLERRM);
END;
/
```
✅ `ali` يطبع `22 ali 85`، و `sami` يطبع `error: too many data found`، و `omar` يطبع `error: Student name not exist`.
**نقطة تصحيح:** `WHEN OTHERS` لازم تكون **آخر** معالج.

### س6
```sql
-- أ) Factorial
DECLARE
  n NUMBER := &n;
  i NUMBER := 1;
  f NUMBER := 1;
BEGIN
  LOOP
    EXIT WHEN i > n;
    f := f * i;
    i := i + 1;
  END LOOP;
  DBMS_OUTPUT.PUT_LINE(n || '! = ' || f);
END;
/
-- ب) LOOP حتى الصفر
DECLARE
  v_num NUMBER := 10;
BEGIN
  LOOP
    EXIT WHEN v_num = 0;
    INSERT INTO t1 VALUES (v_num, 'name_' || v_num);
    v_num := v_num - 2;
  END LOOP;
  COMMIT;
END;
/
```
✅ أ) 5 يعطي `5! = 120`، و 0 يعطي `0! = 1`.   ب) ينضاف 5 سجلات: 10, 8, 6, 4, 2.
**تنبيه:** لو كان الشرط `EXIT WHEN v_num = 0` وبدأت من رقم فردي مثل 9، الحلقة ما تنتهي أبدًا (infinite loop). الأفضل تكتب `EXIT WHEN v_num <= 0`.

### س7
```sql
DECLARE
  CURSOR c_st IS SELECT * FROM students;
  v_row  c_st%ROWTYPE;      -- أو students%ROWTYPE
  v_pass NUMBER := 0;
  v_fail NUMBER := 0;
  v_cnt  NUMBER;
BEGIN
  OPEN c_st;
  LOOP
    FETCH c_st INTO v_row;
    EXIT WHEN c_st%NOTFOUND;
    IF v_row.mark >= 60 THEN
      UPDATE students SET result = 'pass' WHERE id = v_row.id;
      v_pass := v_pass + 1;
    ELSE
      UPDATE students SET result = 'fail' WHERE id = v_row.id;
      v_fail := v_fail + 1;
    END IF;
  END LOOP;
  v_cnt := c_st%ROWCOUNT;   -- لازم قبل CLOSE
  CLOSE c_st;
  COMMIT;
  DBMS_OUTPUT.PUT_LINE('Passed: ' || v_pass);
  DBMS_OUTPUT.PUT_LINE('Failed: ' || v_fail);
  DBMS_OUTPUT.PUT_LINE('Rows fetched: ' || v_cnt);
END;
/
```
✅ `Passed: 6` و `Failed: 2` و `Rows fetched: 8`
**نقطة تصحيح:** قراءة `%ROWCOUNT` بعد `CLOSE` تعطي الخطأ `ORA-01001 invalid cursor`.

### س8
```sql
DECLARE
  CURSOR c_t IS SELECT code, name, salary FROM teachers;
  v_code   teachers.code%TYPE;
  v_name   teachers.name%TYPE;
  v_sal    teachers.salary%TYPE;
  v_inc    teachers.increase%TYPE;
  v_total  NUMBER := 0;
BEGIN
  OPEN c_t;
  LOOP
    FETCH c_t INTO v_code, v_name, v_sal;
    EXIT WHEN c_t%NOTFOUND;

    v_inc := CASE
               WHEN v_sal < 6000 THEN 500
               WHEN v_sal < 8000 THEN 300
               ELSE 200
             END;

    UPDATE teachers
       SET increase = v_inc, salary = salary + v_inc
     WHERE code = v_code;

    DBMS_OUTPUT.PUT_LINE(v_name || ': old=' || v_sal || ' inc=' || v_inc
                         || ' new=' || (v_sal + v_inc));
    v_total := v_total + v_inc;
  END LOOP;
  CLOSE c_t;
  COMMIT;
  DBMS_OUTPUT.PUT_LINE('Total increase = ' || v_total);
END;
/
```
✅ نفس جدول النموذج الأول، و `Total increase = 2400`.

---

# إجابات النموذج الثالث

### س1
```sql
CREATE TABLE products (
  p_id   NUMBER(4) PRIMARY KEY,
  p_name VARCHAR2(30) NOT NULL,
  price  NUMBER(6,2) CHECK (price > 0),
  stock  NUMBER(4) DEFAULT 0
);
INSERT INTO products VALUES (1, 'milk', 6.5, 40);
INSERT INTO products VALUES (2, 'rice', 45, 10);
INSERT INTO products (p_id, p_name, price) VALUES (3, 'tea', 12);  -- stock = 0 تلقائيًا
UPDATE products SET price = price * 1.10 WHERE p_id = 2;          -- 49.5
DELETE FROM products WHERE p_id = 3;
ALTER TABLE products ADD (category VARCHAR2(20));
COMMIT;
```
**نقطة تصحيح:** الـ DEFAULT يشتغل فقط لما ما تذكر العمود في INSERT. لو كتبت `NULL` صراحة ينحفظ NULL.

### س2
```sql
-- أ
SELECT code_inv, COUNT(*) AS items_count
FROM daily GROUP BY code_inv ORDER BY code_inv;
-- ب
SELECT c.code, c.name, SUM(i.amount) AS total
FROM customers c JOIN invoices i ON i.code_cust = c.code
GROUP BY c.code, c.name;
-- ج
SELECT name FROM customers
WHERE code NOT IN (SELECT code_cust FROM invoices);
-- د
SELECT code, inv_date FROM invoices
WHERE inv_date BETWEEN TO_DATE('01/01/2009','DD/MM/YYYY')
                   AND TO_DATE('31/12/2009','DD/MM/YYYY');
--   أو: WHERE EXTRACT(YEAR FROM inv_date) = 2009
--   أو: WHERE TO_CHAR(inv_date,'YYYY') = '2009'
-- هـ
SELECT code, amount FROM invoices
WHERE amount > (SELECT AVG(amount) FROM invoices);
-- و
SELECT address, COUNT(*) FROM customers GROUP BY address;
```
✅
- أ) 200 فيها 3، و 300 فيها 4، و 400 فيها 2، و 500 فيها 3، و 600 فيها 4، و 700 فيها 3، و 800 فيها 3، و 900 فيها 2، و 1000 فيها 1
- ب) khalid(10) مجموعه 527، و khalid(50) مجموعه 32.5، و ali 112، و samear 1094، و belal(70) 552، و belal(80) 314، و majdi 582
- ج) `sami, ratib, salem`
- د) `400` و `800`
- هـ) المتوسط 357.06 تقريبًا، فالفواتير اللي فوقه: `1000, 500, 700, 800`
- و) buraydah 3، و qassim 4، و riadh 1، و unaizah 1، و onayzah 1

**ملاحظة على ب:** لازم تجمع بـ `c.code` مع الاسم، لأن فيه زبونين اسمهم khalid وزبونين اسمهم belal. لو جمعت بالاسم بس بيندمجون.

### س3
```sql
-- أ) swap بدون متغير ثالث
DECLARE
  x NUMBER := 40;
  y NUMBER := 7;
BEGIN
  DBMS_OUTPUT.PUT_LINE('Before: x=' || x || ' y=' || y);
  x := x + y;   -- 47
  y := x - y;   -- 40
  x := x - y;   -- 7
  DBMS_OUTPUT.PUT_LINE('After:  x=' || x || ' y=' || y);
END;
/
-- ب
DECLARE
  v_date invoices.inv_date%TYPE;
  v_amt  invoices.amount%TYPE;
  v_name customers.name%TYPE;
BEGIN
  SELECT i.inv_date, i.amount, c.name
    INTO v_date, v_amt, v_name
    FROM invoices i JOIN customers c ON c.code = i.code_cust
   WHERE i.code = &inv_code;
  DBMS_OUTPUT.PUT_LINE('Date: '     || TO_CHAR(v_date,'DD-MON-YYYY'));
  DBMS_OUTPUT.PUT_LINE('Amount: '   || v_amt);
  DBMS_OUTPUT.PUT_LINE('Customer: ' || v_name);
END;
/
```
✅ ب) الفاتورة 600 تطبع `15-JUN-2004 / 112 / ali`.

### س4
```sql
-- أ) جملة UPDATE وحدة
UPDATE students
SET result = CASE
               WHEN mark >= 90 THEN 'Excellent'
               WHEN mark >= 80 THEN 'Very Good'
               WHEN mark >= 70 THEN 'Good'
               WHEN mark >= 60 THEN 'Medium'
               ELSE 'Fail'
             END;
COMMIT;

-- ب) Simple CASE + ج) SQL%ROWCOUNT
DECLARE
  v_id     students.id%TYPE := &student_id;
  v_mark   students.mark%TYPE;
  v_result students.result%TYPE;
BEGIN
  SELECT mark INTO v_mark FROM students WHERE id = v_id;
  CASE TRUNC(v_mark / 10)
    WHEN 10 THEN v_result := 'Excellent';
    WHEN 9  THEN v_result := 'Excellent';
    WHEN 8  THEN v_result := 'Very Good';
    WHEN 7  THEN v_result := 'Good';
    WHEN 6  THEN v_result := 'Medium';
    ELSE         v_result := 'Fail';
  END CASE;
  UPDATE students SET result = v_result WHERE id = v_id;
  DBMS_OUTPUT.PUT_LINE(SQL%ROWCOUNT || ' row(s) updated');
  COMMIT;
END;
/
```
✅ أ) تتعدّل 8 صفوف. ب) يطبع `1 row(s) updated`.
**الفرق:** Simple CASE يقارن قيمة وحدة بالمساواة (`CASE x WHEN 9`)، أما Searched CASE فيقيّم شروط (`CASE WHEN x >= 90`).
**نقطة تصحيح:** لازم تقرأ `SQL%ROWCOUNT` مباشرة بعد جملة DML، لأن أي جملة SQL بعدها تغيّر قيمته.

### س5
```sql
-- أ) استثناء معرف من المستخدم
DECLARE
  v_id    students.id%TYPE := &student_id;
  v_mark  NUMBER           := &new_mark;
  invalid_mark EXCEPTION;
BEGIN
  IF v_mark > 99 OR v_mark < 0 THEN
    RAISE invalid_mark;
  END IF;

  UPDATE students SET mark = v_mark WHERE id = v_id;
  IF SQL%NOTFOUND THEN
    RAISE NO_DATA_FOUND;
  END IF;
  COMMIT;
  DBMS_OUTPUT.PUT_LINE('Mark updated');
EXCEPTION
  WHEN invalid_mark THEN
    DBMS_OUTPUT.PUT_LINE('error: invalid mark');
  WHEN NO_DATA_FOUND THEN
    DBMS_OUTPUT.PUT_LINE('error: Student number not exist');
END;
/
-- ب) القسمة على صفر
DECLARE
  a NUMBER := &a;
  b NUMBER := &b;
BEGIN
  DBMS_OUTPUT.PUT_LINE('Result = ' || a / b);
EXCEPTION
  WHEN ZERO_DIVIDE THEN
    DBMS_OUTPUT.PUT_LINE('error: division by zero');
END;
/
```
**ليش 99؟** لأن `mark` نوعه `NUMBER(2)`. لو حاولت تخزن 100 يطلع الخطأ `ORA-01438`.
**بديل:** `RAISE_APPLICATION_ERROR(-20001, 'invalid mark');` يوقف البرنامج برسالة خطأ مخصصة.

### س6
```sql
-- أ) جدول الضرب
DECLARE
  n NUMBER := &n;
BEGIN
  FOR i IN 1 .. 10 LOOP
    DBMS_OUTPUT.PUT_LINE(n || ' x ' || i || ' = ' || n * i);
  END LOOP;
END;
/
-- ب) تنازلي
BEGIN
  FOR i IN REVERSE 1 .. 10 LOOP
    DBMS_OUTPUT.PUT_LINE(i);
  END LOOP;
END;
/
-- ج) مجموع الزوجي
DECLARE
  n NUMBER := &n;
  i NUMBER := 2;
  s NUMBER := 0;
BEGIN
  WHILE i <= n LOOP
    s := s + i;
    i := i + 2;
  END LOOP;
  DBMS_OUTPUT.PUT_LINE('Even sum = ' || s);
END;
/
-- (حل بديل: i من 1 و IF MOD(i,2) = 0 THEN s := s + i;)

-- د) FOR مع الخروج عند 0
DECLARE
  TYPE t_nums IS VARRAY(4) OF NUMBER;
  nums t_nums := t_nums(5, 9, 0, 7);
BEGIN
  FOR i IN 1 .. 4 LOOP
    EXIT WHEN nums(i) = 0;
    INSERT INTO t1 VALUES (nums(i), 'st' || nums(i));
  END LOOP;
  COMMIT;
END;
/
```
✅ ب) لاحظ إن `REVERSE 1 .. 10` يتكتب والحد الأصغر أول. لو كتبت `10 .. 1` الحلقة ما تتنفذ ولا مرة.
✅ ج) n = 10 يعطي `30`.   د) ينضاف سجلين فقط: 5 و 9.

### س7
```sql
-- أ
DECLARE
  CURSOR c_pass IS
    SELECT name, mark FROM students WHERE mark >= 60 ORDER BY mark DESC;
BEGIN
  FOR r IN c_pass LOOP
    DBMS_OUTPUT.PUT_LINE(r.name || ' - ' || r.mark);
  END LOOP;
END;
/
-- ب) cursor بباراميتر
DECLARE
  CURSOR c_stud (p_min NUMBER) IS
    SELECT * FROM students WHERE mark >= p_min;
  v_cnt NUMBER;
BEGIN
  v_cnt := 0;
  FOR r IN c_stud(80) LOOP v_cnt := v_cnt + 1; END LOOP;
  DBMS_OUTPUT.PUT_LINE('>= 80 : ' || v_cnt);

  v_cnt := 0;
  FOR r IN c_stud(60) LOOP v_cnt := v_cnt + 1; END LOOP;
  DBMS_OUTPUT.PUT_LINE('>= 60 : ' || v_cnt);
END;
/
-- ج) المتوسط بدون AVG
DECLARE
  CURSOR c IS SELECT mark FROM students;
  v_sum NUMBER := 0;
  v_cnt NUMBER := 0;
BEGIN
  FOR r IN c LOOP
    v_sum := v_sum + r.mark;
    v_cnt := v_cnt + 1;
  END LOOP;
  DBMS_OUTPUT.PUT_LINE('Average = ' || v_sum / v_cnt);
END;
/
```
✅ أ) rajab 99، ثم sami 99، ثم khalid 90، ثم ali 85، ثم sami 78، ثم hani 65 (ترتيب rajab و sami ممكن يتبدل لأن درجتهم متساوية).
✅ ب) `>= 80 : 4` و `>= 60 : 6`   ج) `Average = 77.375`

### س8
```sql
DECLARE
  CURSOR c_t IS SELECT code, name, salary FROM teachers FOR UPDATE;
  v_inc      NUMBER;
  v_max_inc  NUMBER := 0;
  v_max_name teachers.name%TYPE;
BEGIN
  FOR t IN c_t LOOP
    IF t.salary < 6000 THEN
      v_inc := ROUND(t.salary * 0.10);
    ELSIF t.salary < 8000 THEN
      v_inc := ROUND(t.salary * 0.05);
    ELSE
      v_inc := ROUND(t.salary * 0.02);
    END IF;

    UPDATE teachers
       SET increase = v_inc, salary = salary + v_inc
     WHERE CURRENT OF c_t;

    IF v_inc > v_max_inc THEN
      v_max_inc  := v_inc;
      v_max_name := t.name;
    END IF;
  END LOOP;
  COMMIT;
  DBMS_OUTPUT.PUT_LINE('Highest increase: ' || v_max_name || ' (' || v_max_inc || ')');
END;
/
```
✅ الزيادات: khalid 590، و ali 310، و sami 350، و hani 170، و belal 395، و rami 480، و rajab 325. والناتج: `Highest increase: khalid (590)`.

---

# إجابات النموذج الرابع

### س1
الأخطاء الثلاثة:
1. فاصلة ناقصة بعد `amount NUMBER(6,2)`.
2. `FOREIGN KEY code_cust` لازم يكون بين قوسين: `FOREIGN KEY (code_cust) REFERENCES customers(code)`.
3. التاريخ `'15/06/2004'` كنص يعتمد على إعدادات NLS، وغالبًا يطلع خطأ `ORA-01843 not a valid month`. الصح: `TO_DATE('15/06/2004','DD/MM/YYYY')`.

```sql
CREATE TABLE invoices (
  code      NUMBER(4) NOT NULL PRIMARY KEY,
  inv_date  DATE,
  amount    NUMBER(6,2),
  code_cust NUMBER(4) NOT NULL,
  FOREIGN KEY (code_cust) REFERENCES customers(code)
);
INSERT INTO invoices VALUES (600, TO_DATE('15/06/2004','DD/MM/YYYY'), 112, 20);
```
الإدخال `(950, SYSDATE, 100, 555)` **يرفض** بالخطأ `ORA-02291: integrity constraint violated - parent key not found`، لأن ما فيه زبون رقمه 555 في `customers`.

### س2
- أ) `1, 2, 4, 5`
- ب) الصنف 1 ظهر في الفواتير 200 و 300 و 600، فالناتج `10, 20`
- ج) `fine, sugar, tona, coffee`
- د) لأن ما فيه شرط ربط بين الجدولين، فيصير **Cartesian product** (كل زبون × الفاتورة 600، يعني 10 × 1 = 10 صفوف). التصحيح:
```sql
SELECT c.name FROM customers c, invoices i
WHERE i.code_cust = c.code AND i.code = 600;   -- ali
```

### س3
التتبع: `c=25`، `a=12`، `b=25`، `a=12+25=37`
✅ الناتج: `a=37 b=25 c=25`

أخطاء التعريف:
1. `CONSTANT` بدون قيمة ابتدائية. الصح: `v_rate CONSTANT NUMBER := 0.15;`
2. `customers.name%ROWTYPE` خطأ، لأن `%ROWTYPE` للجدول كامل. الصح: `customers.name%TYPE` أو `customers%ROWTYPE`.

### س4
| id | name | mark | result |
|---|---|---|---|
| 21 | khalid | 90 | Excellent |
| 22 | ali | 85 | Very Good |
| 23 | sami | 78 | Good |
| 24 | hani | 65 | Medium |
| 25 | belal | 55 | Fail |
| 26 | rami | 48 | Fail |
| 27 | rajab | 99 | Excellent |
| 28 | sami | 99 | Excellent |

يطبع: `8 rows updated`
لو بدأنا بشرط `>= 60`: CASE يوقف عند **أول شرط صحيح**، فكل اللي درجته 60 أو أكثر بيصير `Medium` (ستة طلاب)، و belal و rami يصيرون `Fail`. **الترتيب في CASE و ELSIF مهم: من الأعلى للأقل.**

### س5
- أ) `22 85`
- ب) `too many` (فيه طالبين اسمهم sami)
- ج) `not found`
- د) البرنامج يوقف بخطأ غير معالج: `ORA-01422: exact fetch returns more than requested number of rows`

### س6
| الدورة | i | s | إدخال؟ |
|---|---|---|---|
| 1 | 1 | 1 | (1, 'n1') |
| 2 | 3 | 4 | (3, 'n4') |
| 3 | 5 | 9 | (5, 'n9') |
| 4 | 7 | 16 | (7, 'n16') |
| 5 | 9 | 25 | لا، لأن 25 > 20 فيطلع EXIT |

✅ الناتج: `i=9 s=25`، وينضاف **4 سجلات**. (لاحظ إن s تجمعت قبل الفحص، فالقيمة الأخيرة 25.)

### س7
1. **خطأ يسبب error:** ما فيه `OPEN c;` قبل الحلقة، فيطلع `ORA-01001: invalid cursor`.
2. **خطأ منطقي:** `EXIT WHEN c%NOTFOUND` جاي **بعد** المعالجة، فآخر سجل يتعالج مرتين (بعد آخر FETCH فاشل، المتغيرات تبقى على قيم آخر سجل). مكانه الصح **مباشرة بعد FETCH**.
3. **خطأ منطقي:** `v_mark > 60` لازم يكون `>= 60`، وإلا الطالب اللي درجته 60 بالضبط بيرسب.
(وزيادة: يفضل تضيف `COMMIT;`.)

```sql
DECLARE
  CURSOR c IS SELECT id, mark FROM students;
  v_id   students.id%TYPE;
  v_mark students.mark%TYPE;
BEGIN
  OPEN c;
  LOOP
    FETCH c INTO v_id, v_mark;
    EXIT WHEN c%NOTFOUND;
    IF v_mark >= 60 THEN
      UPDATE students SET result = 'pass' WHERE id = v_id;
    ELSE
      UPDATE students SET result = 'fail' WHERE id = v_id;
    END IF;
  END LOOP;
  CLOSE c;
  COMMIT;
END;
/
```

### س8
- أ) نفس جدول إجابة س8 في النموذج الأول: 6400، 6500، 7300، 8700، 8200، 5300، 6800.
- ب) مجموع الزيادات = 500+300+300+200+300+500+300 = **2400**
- ج) بعد المرة الأولى صار راتب belal 8200. في المرة الثانية 8200 ≥ 8000، فيأخذ 200 ويصير **8400**، و increase = 200. (لأن الشرط يعتمد على الراتب الحالي اللي تغيّر.)
- د) الراتب **8000 بالضبط** ما يدخل في "7999-6000" ولا في "أكثر من 8000"، فلو كتبت الشرطين حرفيًا (`> 8000`) يضيع. الحل إنك تستخدم `ELSE` للفئة الأخيرة، أو تكتب `>= 8000`، أو `ELSIF salary < 8000`.

---

# ملخص سريع لأهم الأفكار قبل الاختبار

| الفكرة | تذكّر |
|---|---|
| ترتيب الإنشاء | جدول الأب (Parent) قبل الابن، والحذف بالعكس |
| التاريخ | `TO_DATE('15/06/2004','DD/MM/YYYY')` والطباعة بـ `TO_CHAR` |
| الربط | عدد شروط الربط = عدد الجداول − 1، واستخدم `DISTINCT` لما يتكرر الزبون |
| `&var` | النص بين `' '`، والرقم بدونها. وداخل الحلقة **يُسأل مرة وحدة بس** (وقت الترجمة) |
| SELECT INTO | لازم يرجع صف واحد بالضبط، وإلا NO_DATA_FOUND أو TOO_MANY_ROWS |
| `%TYPE` و `%ROWTYPE` | الأول لعمود، والثاني لسجل كامل (جدول أو cursor) |
| CASE | الجملة تنتهي بـ `END CASE;` والتعبير ينتهي بـ `END` |
| IF | `ELSIF` (بدون E الثانية) و `END IF;` |
| LOOP | لازم `EXIT WHEN`، و WHILE يفحص الشرط قبل، و FOR ما يحتاج تعريف عداد |
| FOR REVERSE | `REVERSE 1 .. 10`، والأصغر يتكتب أول دائمًا |
| Cursor يدوي | OPEN ثم FETCH ثم EXIT WHEN %NOTFOUND ثم المعالجة، وبعدها CLOSE |
| Cursor FOR | يفتح ويجلب ويغلق تلقائيًا، والمتغير ما يحتاج تعريف |
| خصائص cursor | `%FOUND` و `%NOTFOUND` و `%ROWCOUNT` و `%ISOPEN` (قبل CLOSE) |
| WHERE CURRENT OF | لازم الـ cursor يكون فيه `FOR UPDATE` |
| بعد DML | `SQL%ROWCOUNT` و `SQL%NOTFOUND`، ولا تنسى `COMMIT` |
| حدود الأنواع | `mark NUMBER(2)` أقصاه 99، و `NUMBER(6,2)` أقصاه 9999.99 |
