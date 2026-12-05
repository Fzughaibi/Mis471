# التعديل على البيانات بـ PL/SQL و IF و CASE (النشاط 4)

> قبل أي برنامج PL/SQL نفّذ: `SET SERVEROUTPUT ON`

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
