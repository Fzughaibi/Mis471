-- النشاط الثامن: المؤشرات الصريحة - تطبيق على جدول المدرسين
-- نفّذ teachers.sql أولاً
SET SERVEROUTPUT ON

DECLARE
  CURSOR c_teachers IS SELECT code, salary FROM teachers FOR UPDATE;
  v_inc teachers.increase%TYPE;
BEGIN
  FOR t IN c_teachers LOOP
    IF t.salary < 6000 THEN
      v_inc := 500;
    ELSIF t.salary BETWEEN 6000 AND 7999 THEN
      v_inc := 300;
    ELSE
      v_inc := 200;
    END IF;

    UPDATE teachers
       SET increase = v_inc,
           salary   = salary + v_inc
     WHERE CURRENT OF c_teachers;
  END LOOP;
  COMMIT;
END;
/

SELECT * FROM teachers;
