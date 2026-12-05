# تصميم وإنشاء الجداول وإدخال البيانات (النشاط 1)

> قبل أي برنامج PL/SQL نفّذ: `SET SERVEROUTPUT ON`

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
