# معالجة الاستثناءات (النشاط 5)

> قبل أي برنامج PL/SQL نفّذ: `SET SERVEROUTPUT ON`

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
