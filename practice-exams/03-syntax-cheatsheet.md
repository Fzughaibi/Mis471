# صيغ الأنشطة 1 إلى 8 – مرجع سريع (Oracle) – نما 471

> قبل أي برنامج PL/SQL نفّذ: `SET SERVEROUTPUT ON`
> كل بلوك PL/SQL ينتهي بـ `/` في سطر لحاله عشان يتنفذ.

| النشاط | الموضوع | القسم |
|---|---|---|
| 1 | تصميم وإنشاء الجداول وإدخال البيانات | 1 |
| 2 | كتابة استعلامات SQL على الجداول | 2 |
| 3 | استعلامات SQL وتعريف المتغيرات ومقدمة في PL/SQL | 2 + 3 |
| 4 | التعديل على البيانات باستخدام PL/SQL وجملة CASE | 4 |
| 5 | معالجة الاستثناءات (Exceptions) | 5 (+ مجموع 1 إلى n في 6) |
| 6 | حلقات التكرار LOOP و WHILE و FOR | 6 |
| 7 | المؤشرات الصريحة (Explicit Cursors) | 7 |
| 8 | تطبيق عملي على جدول المدرسين | 8 |
| إضافي | المستخدمين والصلاحيات، والمنشطات (Triggers) | 9 + 10 |

---

## 1) تصميم وإنشاء الجداول وإدخال البيانات (النشاط 1)

```sql
-- المستخدم (S471user.SQL) – من حساب system
CREATE USER s471user IDENTIFIED BY s471;
GRANT CONNECT, RESOURCE TO s471user;

-- جدول بمفتاح أساسي و NOT NULL
CREATE TABLE customers (
  code    NUMBER(4)    NOT NULL,
  name    VARCHAR2(30),
  address VARCHAR2(30),
  CONSTRAINT pk_customers PRIMARY KEY (code)
);

-- جدول بمفتاح أجنبي (علاقة واحد إلى متعدد) + CHECK + DEFAULT
CREATE TABLE invoices (
  code      NUMBER(4)   NOT NULL,
  inv_date  DATE        DEFAULT SYSDATE,
  amount    NUMBER(6,2) CHECK (amount > 0),
  code_cust NUMBER(4)   NOT NULL,
  CONSTRAINT pk_invoices PRIMARY KEY (code),
  CONSTRAINT fk_inv_cust FOREIGN KEY (code_cust) REFERENCES customers (code)
);

CREATE TABLE items (
  code       NUMBER(4) NOT NULL PRIMARY KEY,   -- قيد على مستوى العمود
  name       VARCHAR2(30),
  quantity   NUMBER(4),
  unit_price NUMBER(6,2)
);

-- مفتاح أساسي مركّب + مفتاحين أجنبيين (جدول الربط)
CREATE TABLE daily (
  code_inv  NUMBER(4) NOT NULL,
  code_item NUMBER(4) NOT NULL,
  quantity  NUMBER(4),
  CONSTRAINT pk_daily      PRIMARY KEY (code_inv, code_item),
  CONSTRAINT fk_daily_inv  FOREIGN KEY (code_inv)  REFERENCES invoices (code),
  CONSTRAINT fk_daily_item FOREIGN KEY (code_item) REFERENCES items (code)
);

-- جداول الأنشطة 4 إلى 8
CREATE TABLE students (id NUMBER(4), name VARCHAR2(30), mark NUMBER(2), result VARCHAR2(10));
CREATE TABLE teachers (code NUMBER(3), name VARCHAR2(20), salary NUMBER(5), increase NUMBER(4));
CREATE TABLE t1 (s_number NUMBER(3), s_name VARCHAR2(30));

-- التعديل على جدول موجود
ALTER TABLE students ADD CONSTRAINT pk_students PRIMARY KEY (id);
ALTER TABLE customers ADD (phone VARCHAR2(15));      -- إضافة عمود
ALTER TABLE customers MODIFY (name VARCHAR2(50));    -- تعديل نوع عمود
ALTER TABLE customers DROP COLUMN phone;             -- حذف عمود
DESC customers;                                      -- عرض بنية الجدول

-- إدخال البيانات
INSERT INTO customers VALUES (10, 'khalid', 'buraydah');
INSERT INTO invoices  VALUES (600, TO_DATE('15/06/2004','DD/MM/YYYY'), 112, 20);
INSERT INTO daily (code_inv, code_item) VALUES (600, 1);       -- تحديد الأعمدة
INSERT INTO students (id, name, mark) VALUES (21, 'khalid', 90);

-- تعديل وحذف
UPDATE items SET unit_price = unit_price * 1.1 WHERE code = 2;
DELETE FROM daily WHERE code_inv = 600;
COMMIT;      -- تثبيت   |   ROLLBACK;  -- تراجع

DROP TABLE daily;   -- الابن قبل الأب
```
**تذكر:** أنشئ وأدخل في جدول الأب (customers) قبل الابن (invoices). النص بين `' '`، والتاريخ بـ `TO_DATE`.

---

## 2) استعلامات SQL (النشاط 2 و 3)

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

---

## 3) تعريف المتغيرات ومقدمة في PL/SQL (النشاط 3)

```sql
-- هيكل البلوك
DECLARE
  -- تعريف المتغيرات (اختياري)
BEGIN
  -- الأوامر (إجباري)
EXCEPTION
  -- معالجة الأخطاء (اختياري)
END;
/

-- أنواع التعريف
DECLARE
  Age       INTEGER;
  FirstName VARCHAR2(30);
  DateBirth DATE;
  Salary    FLOAT := 4308.5;                 -- قيمة ابتدائية
  v_count   NUMBER DEFAULT 0;                -- نفس := 
  v_vat     CONSTANT NUMBER := 0.15;         -- ثابت (لازم له قيمة)
  v_flag    BOOLEAN := TRUE;
  Name      customers.name%TYPE;             -- نفس نوع عمود
  customer  customers%ROWTYPE;               -- نفس نوع سجل كامل
BEGIN
  NULL;                                      -- بلوك فاضي يحتاج NULL;
END;
/

-- الطباعة
DECLARE
  v_num  NUMBER(9)    := 321205412;
  v_name VARCHAR2(30) := 'Sami Ahmed Ali';
  v_date DATE         := TO_DATE('20/5/1997','DD/MM/YYYY');
BEGIN
  DBMS_OUTPUT.PUT_LINE('Student Number: ' || v_num);
  DBMS_OUTPUT.PUT_LINE('Student Name: '   || v_name);
  DBMS_OUTPUT.PUT_LINE('Birth Date: '     || TO_CHAR(v_date,'DD/MM/YYYY'));
END;
/

-- إدخال من المستخدم (متغيرات الإحلال &)
DECLARE
  v_num  NUMBER(9)    := &student_number;            -- رقم بدون تنصيص
  v_name VARCHAR2(30) := '&student_name';            -- نص بين ' '
  v_date DATE         := TO_DATE('&birth_date','DD/MM/YYYY');
BEGIN
  DBMS_OUTPUT.PUT_LINE('Student Number: ' || v_num);
END;
/

-- تبديل (swap)
DECLARE
  a NUMBER := 25;  b NUMBER := 12;  tmp NUMBER;
BEGIN
  DBMS_OUTPUT.PUT_LINE('Before: a=' || a || ' b=' || b);
  tmp := a;  a := b;  b := tmp;
  DBMS_OUTPUT.PUT_LINE('After:  a=' || a || ' b=' || b);
END;
/

-- قراءة من جدول إلى متغير (SELECT INTO) – لازم يرجع صف واحد بالضبط
DECLARE
  v_name customers.name%TYPE;
  v_c    customers%ROWTYPE;
BEGIN
  SELECT name INTO v_name FROM customers WHERE code = 10;
  SELECT *    INTO v_c    FROM customers WHERE code = &code;
  DBMS_OUTPUT.PUT_LINE(v_name || ' / ' || v_c.name || ' ' || v_c.address);
END;
/
```
**تذكر:** الإسناد بـ `:=` والمقارنة بـ `=`. ودمج النصوص بـ `||`.

---

## 4) التعديل على البيانات بـ PL/SQL و IF و CASE (النشاط 4)

```sql
-- UPDATE بشرط داخل PL/SQL
DECLARE
  v_id students.id%TYPE := &student_id;
BEGIN
  UPDATE students SET result = 'pass' WHERE id = v_id AND mark >= 60;
  DBMS_OUTPUT.PUT_LINE(SQL%ROWCOUNT || ' row(s) updated');
  COMMIT;
END;
/

-- IF .. THEN .. ELSE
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

-- IF .. ELSIF (من الأعلى للأقل)
DECLARE
  v_id     students.id%TYPE := &student_id;
  v_mark   students.mark%TYPE;
  v_result students.result%TYPE;
BEGIN
  SELECT mark INTO v_mark FROM students WHERE id = v_id;
  IF v_mark >= 90 THEN    v_result := 'Excellent';
  ELSIF v_mark >= 80 THEN v_result := 'Very Good';
  ELSIF v_mark >= 70 THEN v_result := 'Good';
  ELSIF v_mark >= 60 THEN v_result := 'Medium';
  ELSE                    v_result := 'Fail';
  END IF;
  UPDATE students SET result = v_result WHERE id = v_id;
  COMMIT;
END;
/

-- CASE كتعبير (Expression) – ينتهي بـ END
v_result := CASE
              WHEN v_mark >= 90 THEN 'Excellent'
              WHEN v_mark >= 80 THEN 'Very Good'
              WHEN v_mark >= 70 THEN 'Good'
              WHEN v_mark >= 60 THEN 'Medium'
              ELSE 'Fail'
            END;

-- CASE كجملة (Statement) – ينتهي بـ END CASE;
CASE
  WHEN v_mark >= 90 THEN v_result := 'Excellent';
  WHEN v_mark >= 60 THEN v_result := 'Medium';
  ELSE                   v_result := 'Fail';
END CASE;

-- Simple CASE (مقارنة بالمساواة)
CASE TRUNC(v_mark / 10)
  WHEN 9 THEN v_result := 'Excellent';
  WHEN 8 THEN v_result := 'Very Good';
  ELSE        v_result := 'Other';
END CASE;

-- CASE داخل UPDATE (SQL) يعدل كل الطلاب مرة وحدة
UPDATE students
SET result = CASE WHEN mark >= 60 THEN 'pass' ELSE 'fail' END;
```
**تذكر:** `ELSIF` بدون E الثانية، و `END IF;`. وبعد DML: `SQL%ROWCOUNT` و `SQL%FOUND` و `SQL%NOTFOUND`.

---

## 5) معالجة الاستثناءات (النشاط 5)

```sql
-- NO_DATA_FOUND
DECLARE
  v_s students%ROWTYPE;
BEGIN
  SELECT * INTO v_s FROM students WHERE id = &student_id;
  DBMS_OUTPUT.PUT_LINE(v_s.id || ' ' || v_s.name || ' ' || v_s.mark);
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    DBMS_OUTPUT.PUT_LINE('error: Student number not exist');
END;
/

-- TOO_MANY_ROWS + أكثر من معالج + OTHERS (آخر شي)
DECLARE
  v_s students%ROWTYPE;
BEGIN
  SELECT * INTO v_s FROM students WHERE name = '&student_name';
  DBMS_OUTPUT.PUT_LINE(v_s.id || ' ' || v_s.name);
EXCEPTION
  WHEN TOO_MANY_ROWS THEN DBMS_OUTPUT.PUT_LINE('error: too many data found');
  WHEN NO_DATA_FOUND THEN DBMS_OUTPUT.PUT_LINE('error: Student name not exist');
  WHEN OTHERS        THEN DBMS_OUTPUT.PUT_LINE('error: ' || SQLCODE || ' ' || SQLERRM);
END;
/

-- ZERO_DIVIDE و VALUE_ERROR و DUP_VAL_ON_INDEX
EXCEPTION
  WHEN ZERO_DIVIDE      THEN DBMS_OUTPUT.PUT_LINE('division by zero');
  WHEN VALUE_ERROR      THEN DBMS_OUTPUT.PUT_LINE('wrong value / size');
  WHEN DUP_VAL_ON_INDEX THEN DBMS_OUTPUT.PUT_LINE('duplicate primary key');

-- استثناء من تعريفك (User-defined)
DECLARE
  v_mark NUMBER := &mark;
  invalid_mark EXCEPTION;
BEGIN
  IF v_mark < 0 OR v_mark > 99 THEN
    RAISE invalid_mark;
  END IF;
  DBMS_OUTPUT.PUT_LINE('OK');
EXCEPTION
  WHEN invalid_mark THEN DBMS_OUTPUT.PUT_LINE('error: invalid mark');
END;
/

-- خطأ برسالة خاصة يوقف البرنامج
RAISE_APPLICATION_ERROR(-20001, 'invalid mark');   -- الرقم بين -20000 و -20999
```
**تذكر:** UPDATE/DELETE ما يرفعون NO_DATA_FOUND. افحص `IF SQL%NOTFOUND THEN ...` بنفسك.

---

## 6) حلقات التكرار LOOP و WHILE و FOR (النشاط 5 و 6)

```sql
-- مجموع 1 إلى n بالطرق الثلاث
-- A) LOOP .. END LOOP
DECLARE
  n NUMBER := &n;  i NUMBER := 1;  s NUMBER := 0;
BEGIN
  LOOP
    EXIT WHEN i > n;          -- أو: IF i > n THEN EXIT; END IF;
    s := s + i;
    i := i + 1;
  END LOOP;
  DBMS_OUTPUT.PUT_LINE('Sum = ' || s);
END;
/

-- B) WHILE .. LOOP (يفحص الشرط قبل)
DECLARE
  n NUMBER := &n;  i NUMBER := 1;  s NUMBER := 0;
BEGIN
  WHILE i <= n LOOP
    s := s + i;
    i := i + 1;
  END LOOP;
  DBMS_OUTPUT.PUT_LINE('Sum = ' || s);
END;
/

-- C) FOR .. LOOP (العداد ما يتعرّف وما يتغيّر)
DECLARE
  n NUMBER := &n;  s NUMBER := 0;
BEGIN
  FOR i IN 1 .. n LOOP
    s := s + i;
  END LOOP;
  DBMS_OUTPUT.PUT_LINE('Sum = ' || s);
END;
/

FOR i IN REVERSE 1 .. 10 LOOP ... END LOOP;   -- تنازلي (الأصغر أول)

-- إدخال سجلات في t1 بحلقة
BEGIN
  FOR i IN 1 .. 3 LOOP
    INSERT INTO t1 VALUES (i, 'student' || i);
  END LOOP;
  COMMIT;
END;
/

-- الخروج عند إدخال 0 (قيم متعددة بمصفوفة لأن & يُسأل مرة وحدة)
DECLARE
  TYPE t_nums  IS VARRAY(4) OF NUMBER;
  TYPE t_names IS VARRAY(4) OF VARCHAR2(30);
  nums  t_nums  := t_nums(1, 2, 0, 4);
  names t_names := t_names('khalid', 'ali', 'x', 'sami');
  i     NUMBER  := 1;
BEGIN
  WHILE i <= 4 LOOP
    EXIT WHEN nums(i) = 0;
    INSERT INTO t1 VALUES (nums(i), names(i));
    i := i + 1;
  END LOOP;
  COMMIT;
END;
/
```
**تذكر:** `&` داخل الحلقة يُسأل **مرة وحدة بس** وقت الترجمة. وأي LOOP بدون EXIT صحيح يصير infinite loop.

---

## 7) المؤشرات الصريحة (النشاط 7)

```sql
-- أ) OPEN / FETCH / EXIT WHEN / CLOSE مع %TYPE
DECLARE
  CURSOR c_st IS SELECT id, mark FROM students;
  v_id   students.id%TYPE;
  v_mark students.mark%TYPE;
BEGIN
  OPEN c_st;
  LOOP
    FETCH c_st INTO v_id, v_mark;
    EXIT WHEN c_st%NOTFOUND;            -- مباشرة بعد FETCH
    IF v_mark >= 60 THEN
      UPDATE students SET result = 'pass' WHERE id = v_id;
    ELSE
      UPDATE students SET result = 'fail' WHERE id = v_id;
    END IF;
    DBMS_OUTPUT.PUT_LINE(v_id || ' - ' || v_mark);
  END LOOP;
  DBMS_OUTPUT.PUT_LINE('Rows: ' || c_st%ROWCOUNT);
  CLOSE c_st;
  COMMIT;
END;
/

-- ب) نفس الشي مع %ROWTYPE
DECLARE
  CURSOR c_st IS SELECT * FROM students;
  v_row c_st%ROWTYPE;                   -- أو students%ROWTYPE
BEGIN
  OPEN c_st;
  LOOP
    FETCH c_st INTO v_row;
    EXIT WHEN c_st%NOTFOUND;
    IF v_row.mark >= 60 THEN
      UPDATE students SET result = 'pass' WHERE id = v_row.id;
    ELSE
      UPDATE students SET result = 'fail' WHERE id = v_row.id;
    END IF;
  END LOOP;
  CLOSE c_st;
  COMMIT;
END;
/

-- ج) FOR .. IN (يفتح ويجلب ويغلق تلقائيًا، والمتغير ما يتعرّف)
DECLARE
  CURSOR c_st IS SELECT * FROM students;
BEGIN
  FOR v_row IN c_st LOOP
    IF v_row.mark >= 60 THEN
      UPDATE students SET result = 'pass' WHERE id = v_row.id;
    ELSE
      UPDATE students SET result = 'fail' WHERE id = v_row.id;
    END IF;
  END LOOP;
  COMMIT;
END;
/

-- د) FOR مع استعلام مباشر بدون تعريف cursor
BEGIN
  FOR r IN (SELECT name, mark FROM students WHERE mark >= 60) LOOP
    DBMS_OUTPUT.PUT_LINE(r.name || ' ' || r.mark);
  END LOOP;
END;
/

-- هـ) Cursor بباراميتر
DECLARE
  CURSOR c_st (p_min NUMBER) IS
    SELECT name, mark FROM students WHERE mark >= p_min;
BEGIN
  FOR r IN c_st(80) LOOP
    DBMS_OUTPUT.PUT_LINE(r.name || ' ' || r.mark);
  END LOOP;
END;
/
```
**خصائص المؤشر:** `%FOUND` و `%NOTFOUND` و `%ROWCOUNT` و `%ISOPEN`. استخدمها قبل `CLOSE`، لأن بعده تطلع `ORA-01001 invalid cursor` (ما عدا `%ISOPEN`).

---

## 8) تطبيق عملي على جدول المدرسين (النشاط 8)

| الراتب | الزيادة |
|---|---|
| أقل من 6000 | 500 |
| 6000 – 7999 | 300 |
| 8000 فأكثر | 200 |

```sql
-- أ) FOR UPDATE + WHERE CURRENT OF
DECLARE
  CURSOR c_t IS SELECT code, salary FROM teachers FOR UPDATE;
  v_inc teachers.increase%TYPE;
BEGIN
  FOR t IN c_t LOOP
    IF t.salary < 6000 THEN
      v_inc := 500;
    ELSIF t.salary BETWEEN 6000 AND 7999 THEN
      v_inc := 300;
    ELSE                                  -- ELSE يغطي 8000 بالضبط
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

-- ب) OPEN / FETCH / CLOSE مع CASE و WHERE code =
DECLARE
  CURSOR c_t IS SELECT * FROM teachers;
  v_t   c_t%ROWTYPE;
  v_inc teachers.increase%TYPE;
BEGIN
  OPEN c_t;
  LOOP
    FETCH c_t INTO v_t;
    EXIT WHEN c_t%NOTFOUND;
    v_inc := CASE
               WHEN v_t.salary < 6000 THEN 500
               WHEN v_t.salary < 8000 THEN 300
               ELSE 200
             END;
    UPDATE teachers SET increase = v_inc, salary = salary + v_inc
     WHERE code = v_t.code;
    DBMS_OUTPUT.PUT_LINE(v_t.name || ': ' || v_t.salary || ' + ' || v_inc
                         || ' = ' || (v_t.salary + v_inc));
  END LOOP;
  CLOSE c_t;
  COMMIT;
END;
/
SELECT * FROM teachers;
```
✅ الناتج: khalid 6400، و ali 6500، و sami 7300، و hani 8700، و belal 8200، و rami 5300، و rajab 6800. ومجموع الزيادات 2400.

---

## 9) المستخدمين والصلاحيات (إضافي)

```sql
CREATE USER ali IDENTIFIED BY pass123;

-- صلاحيات النظام
GRANT CREATE SESSION TO ali;
GRANT CREATE TABLE, CREATE VIEW, CREATE PROCEDURE, CREATE TRIGGER TO ali;
GRANT CONNECT, RESOURCE TO ali;
ALTER USER ali QUOTA UNLIMITED ON users;

-- صلاحيات على كائن
GRANT SELECT ON students TO ali;
GRANT SELECT, INSERT, UPDATE ON students TO ali;
GRANT UPDATE (result) ON students TO ali;
GRANT ALL ON students TO ali;
GRANT SELECT ON students TO ali WITH GRANT OPTION;
GRANT SELECT ON students TO PUBLIC;

-- سحب
REVOKE INSERT, UPDATE ON students FROM ali;
REVOKE CREATE TABLE FROM ali;

ALTER USER ali IDENTIFIED BY newpass;
ALTER USER ali ACCOUNT LOCK;
DROP USER ali CASCADE;

SELECT * FROM s471user.students;   -- من مستخدم ثاني
```
**تذكر:** صلاحيات النظام `TO user`، وصلاحيات الكائن `ON table TO user`، والسحب بـ `FROM`.

---

## 10) المنشطات Triggers (إضافي)

```sql
CREATE OR REPLACE TRIGGER trg_check_mark
BEFORE INSERT OR UPDATE ON students
FOR EACH ROW
BEGIN
  IF :NEW.mark < 0 OR :NEW.mark > 99 THEN
    RAISE_APPLICATION_ERROR(-20001, 'invalid mark');
  END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_set_result
BEFORE INSERT OR UPDATE OF mark ON students
FOR EACH ROW
BEGIN
  IF :NEW.mark >= 60 THEN :NEW.result := 'pass';
  ELSE                    :NEW.result := 'fail';
  END IF;
END;
/

CREATE TABLE salary_log (code NUMBER(3), old_sal NUMBER(5), new_sal NUMBER(5),
                         action VARCHAR2(10), log_date DATE);

CREATE OR REPLACE TRIGGER trg_salary_log
AFTER INSERT OR UPDATE OR DELETE ON teachers
FOR EACH ROW
BEGIN
  IF INSERTING THEN
    INSERT INTO salary_log VALUES (:NEW.code, NULL, :NEW.salary, 'INSERT', SYSDATE);
  ELSIF UPDATING THEN
    INSERT INTO salary_log VALUES (:NEW.code, :OLD.salary, :NEW.salary, 'UPDATE', SYSDATE);
  ELSIF DELETING THEN
    INSERT INTO salary_log VALUES (:OLD.code, :OLD.salary, NULL, 'DELETE', SYSDATE);
  END IF;
END;
/

ALTER TRIGGER trg_check_mark DISABLE;
ALTER TRIGGER trg_check_mark ENABLE;
DROP TRIGGER trg_check_mark;
```
**تذكر:** `:NEW` و `:OLD` بس مع `FOR EACH ROW`، وتعديل `:NEW` بس في `BEFORE`. وما فيه `:OLD` في INSERT، ولا `:NEW` في DELETE.
