# تعريف المتغيرات ومقدمة في PL/SQL (النشاط 3)

> قبل أي برنامج PL/SQL نفّذ: `SET SERVEROUTPUT ON`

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
