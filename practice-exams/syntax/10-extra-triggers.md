# المنشطات Triggers (إضافي)

> قبل أي برنامج PL/SQL نفّذ: `SET SERVEROUTPUT ON`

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
