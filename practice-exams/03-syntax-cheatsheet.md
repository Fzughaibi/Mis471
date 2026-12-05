# صيغ الإنشاء – مرجع سريع (Oracle) – نما 471

> قبل أي برنامج PL/SQL نفّذ: `SET SERVEROUTPUT ON`

---

## 1) الجداول (Tables)

```sql
-- جدول بمفتاح أساسي و NOT NULL و CHECK و DEFAULT
CREATE TABLE customers (
  code    NUMBER(4)    NOT NULL,
  name    VARCHAR2(30),
  address VARCHAR2(30),
  CONSTRAINT pk_customers PRIMARY KEY (code)
);

-- جدول بمفتاح أجنبي
CREATE TABLE invoices (
  code      NUMBER(4)   NOT NULL,
  inv_date  DATE        DEFAULT SYSDATE,
  amount    NUMBER(6,2) CHECK (amount > 0),
  code_cust NUMBER(4)   NOT NULL,
  CONSTRAINT pk_invoices PRIMARY KEY (code),
  CONSTRAINT fk_inv_cust FOREIGN KEY (code_cust) REFERENCES customers (code)
);

-- مفتاح أساسي مركّب
CREATE TABLE daily (
  code_inv  NUMBER(4) NOT NULL,
  code_item NUMBER(4) NOT NULL,
  quantity  NUMBER(4),
  CONSTRAINT pk_daily PRIMARY KEY (code_inv, code_item)
);

-- التعديل على جدول موجود
ALTER TABLE daily ADD CONSTRAINT fk_daily_inv
  FOREIGN KEY (code_inv) REFERENCES invoices (code);
ALTER TABLE customers ADD (phone VARCHAR2(15));      -- إضافة عمود
ALTER TABLE customers MODIFY (name VARCHAR2(50));    -- تعديل نوع عمود
ALTER TABLE customers DROP COLUMN phone;             -- حذف عمود

-- إدخال وتعديل وحذف
INSERT INTO invoices VALUES (600, TO_DATE('15/06/2004','DD/MM/YYYY'), 112, 20);
INSERT INTO daily (code_inv, code_item) VALUES (600, 1);
UPDATE items SET unit_price = unit_price * 1.1 WHERE code = 2;
DELETE FROM daily WHERE code_inv = 600;
COMMIT;

DROP TABLE daily;   -- الابن قبل الأب
```

---

## 2) المستخدمين والصلاحيات (Users & Privileges)

```sql
-- إنشاء مستخدم (من حساب system أو مستخدم عنده صلاحية DBA)
CREATE USER ali IDENTIFIED BY pass123;

-- صلاحيات النظام (System privileges)
GRANT CREATE SESSION TO ali;                       -- يقدر يسجل دخول
GRANT CREATE TABLE, CREATE VIEW, CREATE PROCEDURE, CREATE TRIGGER TO ali;
GRANT CONNECT, RESOURCE TO ali;                    -- أدوار جاهزة (Roles)
ALTER USER ali QUOTA UNLIMITED ON users;           -- مساحة لإنشاء الجداول

-- صلاحيات على كائن (Object privileges)
GRANT SELECT ON students TO ali;
GRANT SELECT, INSERT, UPDATE ON students TO ali;
GRANT UPDATE (result) ON students TO ali;          -- على عمود معيّن
GRANT ALL ON students TO ali;
GRANT SELECT ON students TO ali WITH GRANT OPTION; -- يقدر يعطيها لغيره
GRANT SELECT ON students TO PUBLIC;                -- للجميع

-- سحب الصلاحيات
REVOKE INSERT, UPDATE ON students FROM ali;
REVOKE CREATE TABLE FROM ali;

-- تغيير كلمة المرور / قفل / حذف
ALTER USER ali IDENTIFIED BY newpass;
ALTER USER ali ACCOUNT LOCK;
DROP USER ali CASCADE;

-- المستخدم ali يستعلم من جدول مستخدم ثاني:
SELECT * FROM s471user.students;
```
**تذكر:** صلاحيات النظام تُعطى بـ `TO user`، وصلاحيات الكائن تحتاج `ON table TO user`. السحب يكون بـ `FROM`.

---

## 3) المنشطات (Triggers)

```sql
-- يمنع درجة غير صحيحة قبل الإدخال أو التعديل
CREATE OR REPLACE TRIGGER trg_check_mark
BEFORE INSERT OR UPDATE ON students
FOR EACH ROW
BEGIN
  IF :NEW.mark < 0 OR :NEW.mark > 99 THEN
    RAISE_APPLICATION_ERROR(-20001, 'invalid mark');
  END IF;
END;
/

-- يحسب النتيجة تلقائيًا عند الإدخال أو تعديل الدرجة
CREATE OR REPLACE TRIGGER trg_set_result
BEFORE INSERT OR UPDATE OF mark ON students
FOR EACH ROW
BEGIN
  IF :NEW.mark >= 60 THEN
    :NEW.result := 'pass';
  ELSE
    :NEW.result := 'fail';
  END IF;
END;
/

-- AFTER trigger يسجل التغيير في جدول ثاني، ويستخدم INSERTING/UPDATING/DELETING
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

-- تعطيل / تفعيل / حذف
ALTER TRIGGER trg_check_mark DISABLE;
ALTER TRIGGER trg_check_mark ENABLE;
DROP TRIGGER trg_check_mark;
```
**تذكر:** `:NEW` و `:OLD` تشتغل بس مع `FOR EACH ROW`. وتقدر تغيّر `:NEW` فقط في `BEFORE`. في INSERT ما فيه `:OLD`، وفي DELETE ما فيه `:NEW`. ورقم الخطأ في `RAISE_APPLICATION_ERROR` لازم يكون بين -20000 و -20999.

---

## 4) المؤشرات الصريحة (Explicit Cursors)

```sql
-- أ) يدوي: OPEN / FETCH / EXIT WHEN / CLOSE مع %TYPE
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
    DBMS_OUTPUT.PUT_LINE(v_id || ' ' || v_name || ' ' || v_mark);
  END LOOP;
  DBMS_OUTPUT.PUT_LINE('Rows: ' || c_st%ROWCOUNT);
  CLOSE c_st;
END;
/

-- ب) يدوي مع %ROWTYPE
DECLARE
  CURSOR c_st IS SELECT * FROM students;
  v_row c_st%ROWTYPE;
BEGIN
  OPEN c_st;
  LOOP
    FETCH c_st INTO v_row;
    EXIT WHEN c_st%NOTFOUND;
    DBMS_OUTPUT.PUT_LINE(v_row.id || ' ' || v_row.name);
  END LOOP;
  CLOSE c_st;
END;
/

-- ج) Cursor FOR loop (يفتح ويجلب ويغلق تلقائيًا)
DECLARE
  CURSOR c_st IS SELECT * FROM students;
BEGIN
  FOR r IN c_st LOOP
    DBMS_OUTPUT.PUT_LINE(r.id || ' ' || r.name);
  END LOOP;
END;
/

-- د) Cursor بباراميتر
DECLARE
  CURSOR c_st (p_min NUMBER) IS
    SELECT name, mark FROM students WHERE mark >= p_min;
BEGIN
  FOR r IN c_st(80) LOOP
    DBMS_OUTPUT.PUT_LINE(r.name || ' ' || r.mark);
  END LOOP;
END;
/

-- هـ) FOR UPDATE + WHERE CURRENT OF (النشاط 8)
DECLARE
  CURSOR c_t IS SELECT salary FROM teachers FOR UPDATE;
  v_inc teachers.increase%TYPE;
BEGIN
  FOR t IN c_t LOOP
    IF t.salary < 6000 THEN v_inc := 500;
    ELSIF t.salary < 8000 THEN v_inc := 300;
    ELSE v_inc := 200;
    END IF;
    UPDATE teachers SET increase = v_inc, salary = salary + v_inc
     WHERE CURRENT OF c_t;
  END LOOP;
  COMMIT;
END;
/
```
**خصائص المؤشر:** `%FOUND` و `%NOTFOUND` و `%ROWCOUNT` و `%ISOPEN`. استخدمها قبل `CLOSE`، لأن بعده تطلع `ORA-01001 invalid cursor` (ما عدا `%ISOPEN`).
**المؤشر الضمني بعد DML:** `SQL%ROWCOUNT` و `SQL%FOUND` و `SQL%NOTFOUND`.
