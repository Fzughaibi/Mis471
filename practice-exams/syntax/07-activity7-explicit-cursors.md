# المؤشرات الصريحة (النشاط 7)

> قبل أي برنامج PL/SQL نفّذ: `SET SERVEROUTPUT ON`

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
