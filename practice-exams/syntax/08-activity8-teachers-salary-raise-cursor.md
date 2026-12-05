# تطبيق عملي على جدول المدرسين (النشاط 8)

> قبل أي برنامج PL/SQL نفّذ: `SET SERVEROUTPUT ON`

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
