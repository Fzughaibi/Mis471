# حلقات التكرار LOOP و WHILE و FOR (النشاط 5 و 6)

> قبل أي برنامج PL/SQL نفّذ: `SET SERVEROUTPUT ON`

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
