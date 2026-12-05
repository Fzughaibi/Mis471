# المستخدمين والصلاحيات (إضافي)

> قبل أي برنامج PL/SQL نفّذ: `SET SERVEROUTPUT ON`

```sql
CREATE USER ali IDENTIFIED BY pass123;

-- صلاحيات النظام
GRANT CREATE SESSION TO ali;
GRANT CREATE TABLE, CREATE VIEW, CREATE PROCEDURE, CREATE TRIGGER TO ali;
GRANT CONNECT, RESOURCE TO ali;
ALTER USER ali QUOTA UNLIMITED ON users;

-- صلاحيات على كائن
GRANT SELECT ON students TO ali;
GRANT SELECT, INSERT, UPDATE ON students TO ali;
GRANT UPDATE (result) ON students TO ali;
GRANT ALL ON students TO ali;
GRANT SELECT ON students TO ali WITH GRANT OPTION;
GRANT SELECT ON students TO PUBLIC;

-- سحب
REVOKE INSERT, UPDATE ON students FROM ali;
REVOKE CREATE TABLE FROM ali;

ALTER USER ali IDENTIFIED BY newpass;
ALTER USER ali ACCOUNT LOCK;
DROP USER ali CASCADE;

SELECT * FROM s471user.students;   -- من مستخدم ثاني
```
**تذكر:** صلاحيات النظام `TO user`، وصلاحيات الكائن `ON table TO user`، والسحب بـ `FROM`.
