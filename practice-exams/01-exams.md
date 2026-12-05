# اختبارات عملية تجريبية – نما 471 (الأنشطة 1 إلى 8)

**طريقة الاستخدام:** حل كل نموذج على Oracle (SQL Developer أو SQL*Plus) بدون ما تشوف الإجابات، وبعدين صحّح نفسك من ملف الإجابات.
كل نموذج فيه 8 أسئلة، سؤال لكل نشاط، والنماذج الأربعة تغطي أفكار مختلفة للنشاط نفسه.
النموذج الرابع مختلف: تتبع مخرجات واكتشاف أخطاء (الأسئلة اللي تجي "اكتب ناتج البرنامج" أو "صحح الخطأ").

> قبل أي برنامج PL/SQL نفّذ: `SET SERVEROUTPUT ON`

## البيانات المستخدمة (للمرجعية)

**customers:** (10 khalid buraydah) (20 ali riadh) (30 sami unaizah) (40 ratib buraydah) (50 khalid buraydah) (60 samear qassim) (70 belal qassim) (80 belal qassim) (90 majdi qassim) (100 salem onayzah)

**invoices (code, inv_date, amount, code_cust):** (1000, 22/05/2008, 582, 90) (400, 02/08/2009, 32.5, 50) (500, 02/05/2010, 552, 60) (600, 15/06/2004, 112, 20) (700, 12/05/2010, 542, 60) (800, 02/09/2009, 552, 70) (900, 02/06/2010, 314, 80) (200, 20/08/2010, 312.5, 10) (300, 20/05/2008, 214.5, 10)

**items (code, name, quantity, unit_price):** (1 fine 6 12.5) (2 sugar 20 22.5) (3 tona 60 2.5) (4 coffee 6 25.5) (5 pepsi 161 1.5) (6 meat 16 52.5) (7 fish 6 10.5) (8 sardean 34 2.5) (9 tomatoes 15 35)

**daily (code_inv, code_item):** 200→1,2,3 | 300→1,2,4,5 | 400→9,8 | 500→6,7,8 | 600→1,2,3,4 | 700→7,8,6 | 800→5,6,7 | 900→8,9 | 1000→9

**students (id, name, mark, result):** (21 khalid 90) (22 ali 85) (23 sami 78) (24 hani 65) (25 belal 55) (26 rami 48) (27 rajab 99) (28 sami 99) ، و result فاضي. ملاحظة: mark نوعه NUMBER(2).

**teachers (code, name, salary, increase):** (21 khalid 5900) (22 ali 6200) (23 sami 7000) (24 hani 8500) (25 belal 7900) (26 rami 4800) (27 rajab 6500) ، و increase فاضي.

---

# النموذج الأول (قريب جدًا من أسئلة الدليل)

**س1 (النشاط 1 – إنشاء الجداول):**
أنشئ الجدولين `customers` و `invoices` حسب المواصفات في الدليل، مع:
- مفتاح أساسي (Primary Key) على `code` في كل جدول.
- مفتاح أجنبي (Foreign Key) من `invoices.code_cust` إلى `customers.code`.

ثم أدخل الزبونين 10 و 20 والفاتورتين 600 و 200 بتواريخها الصحيحة.

**س2 (النشاط 2 – استعلامات):**
اكتب جمل SQL لكل من:
- أ) ما اسم الزبون صاحب الفاتورة رقم 700؟
- ب) ما أسماء الأصناف اللي ظهرت في الفاتورة رقم 500؟
- ج) ما أرقام الفواتير اللي ظهرت فيها السلعة `meat`؟
- د) ما أسماء الزبائن اللي اشتروا السلعة `meat`؟ (بدون تكرار)

**س3 (النشاط 3 – المتغيرات ومقدمة PL/SQL):**
- أ) عرّف المتغيرات التالية: `v_code` عدد صحيح، `v_city` نص طوله 25، `v_today` تاريخ قيمته الابتدائية تاريخ اليوم، `v_vat` ثابت (constant) قيمته 0.15، `v_price` بنفس نوع الحقل `unit_price` في جدول `items`، و `v_inv` بنفس نوع سجل جدول `invoices`.
- ب) اكتب برنامج يطبع بيانات موظف بهذا الشكل:
```
Employee ID: 5501
Employee Name: Fahad Saleh
Hire Date: 01/09/2020
```

**س4 (النشاط 4 – التعديل و IF):**
اكتب برنامج PL/SQL يطلب من المستخدم رقم الطالب، ثم يخزّن `pass` في حقل `result` إذا كانت درجته 60 أو أكثر، و `fail` إذا كانت أقل من 60.

**س5 (النشاط 5 – الاستثناءات):**
اكتب برنامج يطبع (الرقم، الاسم، الدرجة) للطالب اللي يدخل المستخدم رقمه. إذا الرقم غير موجود يطبع:
`error: Student number not exist`

**س6 (النشاط 5 و 6 – التكرار):**
- أ) اكتب برنامج يحسب مجموع الأعداد من 1 إلى n باستخدام `WHILE .. LOOP`.
- ب) أنشئ الجدول `t1 (s_number number(3), s_name varchar2(30))`، ثم اكتب برنامج يضيف 5 سجلات للجدول باستخدام `FOR .. LOOP`، بحيث الرقم من 1 إلى 5 والاسم `'student1'`, `'student2'` ... إلخ.

**س7 (النشاط 7 – المؤشرات الصريحة):**
اكتب برنامج يستخدم Explicit Cursor مع `LOOP … EXIT WHEN` ومتغيرات من نوع `%TYPE`، يعدّل `result` لكل الطلاب إلى `pass` إذا الدرجة ≥ 60 وإلا `fail`، ويطبع رقم واسم ودرجة كل طالب.

**س8 (النشاط 8 – المؤشرات على جدول المدرسين):**
باستخدام Explicit Cursor، أدخل قيمة الزيادة في حقل `increase` وزد الراتب حسب الجدول:

| الراتب | الزيادة |
|---|---|
| أقل من 6000 | 500 |
| من 6000 إلى 7999 | 300 |
| 8000 فأكثر | 200 |

---

# النموذج الثاني (نفس الأفكار بصياغة مختلفة)

**س1 (النشاط 1):**
أنشئ الجدولين `items` و `daily`، بحيث:
- المفتاح الأساسي في `daily` مركّب من `(code_inv, code_item)`.
- `daily.code_item` مفتاح أجنبي يشير إلى `items.code`.
- أضف المفتاح الأجنبي `daily.code_inv → invoices.code` **بجملة ALTER TABLE منفصلة** (مو داخل CREATE).

ثم أدخل الصنفين 1 و 2، وسجلّي daily التاليين: (600, 1) و (600, 2).

**س2 (النشاط 2):**
- أ) ما رقم السلعة `tomatoes`؟
- ب) ما أرقام الزبائن اللي اشتروا السلعة `tomatoes`؟ (بدون تكرار)
- ج) ما أسماء الزبائن اللي اشتروا `tomatoes`؟
- د) ما أسماء الأصناف اللي اشتراها الزبون `samear`؟ (بدون تكرار)
- هـ) ما أرقام الفواتير اللي تخص زبائن عنوانهم `qassim`؟

**س3 (النشاط 3):**
- أ) اكتب برنامج يطلب من المستخدم رقم زبون، ثم يقرأ سجله كاملًا من جدول `customers` في متغير من نوع `%ROWTYPE` ويطبع الاسم والعنوان.
- ب) اكتب برنامج يدخل فيه المستخدم رقم واسم وتاريخ ميلاد طالب (متغيرات إحلال `&`) ثم يطبعها بنفس شكل مثال الدليل.

**س4 (النشاط 4 – CASE):**
اكتب برنامج يطلب رقم الطالب ثم يعدّل `result` حسب الجدول التالي **باستخدام جملة CASE**:

| النتيجة | من | إلى |
|---|---|---|
| Excellent | 90 | 100 |
| Very Good | 80 | أقل من 90 |
| Good | 70 | أقل من 80 |
| Medium | 60 | أقل من 70 |
| Fail | 0 | أقل من 60 |

**س5 (النشاط 5):**
اكتب برنامج يطبع بيانات الطالب اللي يدخل المستخدم **اسمه**:
- إذا الاسم مكرر (مثل `sami`) يطبع: `error: too many data found`
- إذا الاسم غير موجود يطبع: `error: Student name not exist`
- أي خطأ ثاني يطبع: `unexpected error` مع رسالة الخطأ (`SQLERRM`).

**س6 (النشاط 5 و 6):**
- أ) اكتب برنامج يحسب مضروب (factorial) العدد n باستخدام `LOOP .. END LOOP` و `EXIT WHEN`.
- ب) اكتب برنامج يضيف سجلات إلى `t1` باستخدام `LOOP .. END LOOP`، تبدأ الأرقام من 10 وتنقص 2 كل مرة (10, 8, 6, ...) ويستمر بالإدخال **حتى يوصل الرقم إلى 0** (الصفر ما ينضاف). الاسم يكون `'name_'` + الرقم.

**س7 (النشاط 7):**
اكتب برنامج بـ Explicit Cursor مع `LOOP … EXIT WHEN` ومتغير من نوع `%ROWTYPE` يعدّل `result` (pass/fail)، وفي النهاية يطبع:
- عدد الطلاب الناجحين وعدد الراسبين.
- عدد السجلات اللي مرّ عليها المؤشر (باستخدام `%ROWCOUNT`).

**س8 (النشاط 8):**
نفس مسألة الزيادة على جدول المدرسين، لكن:
- استخدم `OPEN / FETCH / CLOSE` (مو `FOR .. IN`).
- استخدم `CASE` بدل `IF`.
- اطبع لكل مدرس: الاسم، الراتب القديم، الزيادة، الراتب الجديد.
- اطبع في النهاية مجموع الزيادات لكل المدرسين.

---

# النموذج الثالث (أفكار أصعب وتنويعات محتملة)

**س1 (النشاط 1):**
- أ) أنشئ جدول `products (p_id number(4) primary key, p_name varchar2(30) not null, price number(6,2) check (price > 0), stock number(4) default 0)`.
- ب) أدخل 3 منتجات، واحد منها بدون قيمة لـ `stock`.
- ج) عدّل سعر المنتج رقم 2 بزيادة 10% بجملة UPDATE.
- د) احذف المنتج رقم 3.
- هـ) أضف عمود جديد `category varchar2(20)` للجدول.

**س2 (النشاط 2 – تنويعات):**
- أ) كم صنف في كل فاتورة؟ (رقم الفاتورة + العدد)
- ب) مجموع مبالغ الفواتير (amount) لكل زبون مع اسمه.
- ج) أسماء الزبائن اللي ما عندهم أي فاتورة.
- د) الفواتير اللي تاريخها في سنة 2009.
- هـ) الفواتير اللي مبلغها أكبر من متوسط مبالغ كل الفواتير.
- و) عدد الزبائن في كل مدينة (address).

**س3 (النشاط 3):**
- أ) اكتب برنامج يبدّل (swap) قيمتي متغيرين `x = 40` و `y = 7` **بدون استخدام متغير ثالث**، ويطبع القيم قبل وبعد.
- ب) اكتب برنامج يطلب من المستخدم رقم فاتورة، ويطبع تاريخها بصيغة `DD-MON-YYYY` ومبلغها واسم الزبون صاحبها (استخدم `SELECT … INTO` مع join).

**س4 (النشاط 4):**
- أ) عدّل `result` لكل الطلاب (Excellent / Very Good / Good / Medium / Fail) **بجملة UPDATE وحدة** فيها CASE (SQL مو حلقة).
- ب) اكتب برنامج يطلب رقم الطالب ويستخدم **simple CASE** (`CASE v_x WHEN ...`) بناءً على `TRUNC(mark/10)` لتحديد النتيجة نفسها.
- ج) في البرنامجين، اطبع عدد الصفوف اللي تعدّلت باستخدام `SQL%ROWCOUNT`.

**س5 (النشاط 5):**
- أ) اكتب برنامج يطلب رقم طالب ودرجة جديدة. إذا الدرجة أكبر من 99 أو أقل من 0 ارفع استثناء من تعريفك (`invalid_mark`) واطبع `error: invalid mark`. وإذا الطالب غير موجود اطبع `error: Student number not exist` (تلميح: `SQL%NOTFOUND` بعد UPDATE ما يرفع NO_DATA_FOUND تلقائيًا).
- ب) اكتب برنامج يقسم عددين يدخلهم المستخدم، ويعالج القسمة على صفر بـ `ZERO_DIVIDE`.

**س6 (النشاط 6):**
- أ) اطبع جدول الضرب للعدد n (من 1 إلى 10) باستخدام `FOR`.
- ب) اطبع الأعداد من 10 إلى 1 تنازليًا باستخدام `FOR … REVERSE`.
- ج) احسب مجموع الأعداد الزوجية فقط من 1 إلى n باستخدام `WHILE`.
- د) أضف 4 سجلات إلى `t1` باستخدام `FOR`، والأرقام المدخلة مخزنة في القائمة `(5, 9, 0, 7)` ، بحيث إذا وصل للرقم 0 يخرج من الحلقة.

**س7 (النشاط 7):**
- أ) اكتب برنامج بـ `FOR … IN` cursor يطبع أسماء ودرجات الطلاب الناجحين فقط مرتبين تنازليًا حسب الدرجة.
- ب) اكتب cursor **بباراميتر** `c_stud(p_min NUMBER)` يرجع الطلاب اللي درجتهم ≥ p_min، وافتحه مرة بـ 80 ومرة بـ 60 واطبع عدد الطلاب في كل مرة.
- ج) احسب متوسط درجات الطلاب باستخدام cursor (بدون `AVG`).

**س8 (النشاط 8):**
باستخدام cursor مع `FOR UPDATE` و `WHERE CURRENT OF`، زد رواتب المدرسين **بنسبة مئوية**:
- أقل من 6000: زيادة 10%
- من 6000 إلى 7999: زيادة 5%
- 8000 فأكثر: زيادة 2%

خزّن مقدار الزيادة (مقرّب لأقرب عدد صحيح) في `increase`، واطبع اسم المدرس اللي أخذ أعلى زيادة.

---

# النموذج الرابع (تتبع المخرجات واكتشاف الأخطاء)

**س1 (النشاط 1):** الجملة التالية فيها 3 أخطاء، صححها:
```sql
CREATE TABLE invoices (
  code      NUMBER(4) NOT NULL PRIMARY KEY,
  inv_date  DATE,
  amount    NUMBER(6,2)
  code_cust NUMBER(4) NOT NULL,
  FOREIGN KEY code_cust REFERENCES customers(code)
);
INSERT INTO invoices VALUES (600, '15/06/2004', 112, 20);
```
وبعد التصحيح: ماذا يحدث لو نفّذت `INSERT INTO invoices VALUES (950, SYSDATE, 100, 555);` ؟ ولماذا؟

**س2 (النشاط 2):** اكتب ناتج كل استعلام (بدون تشغيل):
```sql
-- أ
SELECT code_item FROM daily WHERE code_inv = 300;
-- ب
SELECT DISTINCT i.code_cust
FROM invoices i JOIN daily d ON d.code_inv = i.code
WHERE d.code_item = 1;
-- ج
SELECT it.name
FROM customers c JOIN invoices i ON i.code_cust = c.code
     JOIN daily d ON d.code_inv = i.code
     JOIN items it ON it.code = d.code_item
WHERE c.name = 'ali' AND i.inv_date = TO_DATE('2004/06/15','YYYY/MM/DD');
```
د) ليش لو كتبنا `SELECT name FROM customers c, invoices i WHERE i.code = 600;` يطلع 10 صفوف بدل صف واحد؟ صحّحه.

**س3 (النشاط 3):** ما ناتج البرنامج؟
```sql
DECLARE
  a NUMBER := 25;
  b NUMBER := 12;
  c NUMBER;
BEGIN
  c := a;
  a := b;
  b := c;
  a := a + b;
  DBMS_OUTPUT.PUT_LINE('a=' || a || ' b=' || b || ' c=' || c);
END;
/
```
وما الخطأ في هذا التعريف؟
```sql
DECLARE
  v_rate CONSTANT NUMBER;
  v_name customers.name%ROWTYPE;
BEGIN
  NULL;
END;
```

**س4 (النشاط 4):** بعد تنفيذ البرنامج التالي على جدول الطلاب الأصلي، ما قيمة `result` لكل طالب؟
```sql
BEGIN
  UPDATE students
  SET result = CASE
                 WHEN mark >= 90 THEN 'Excellent'
                 WHEN mark >= 80 THEN 'Very Good'
                 WHEN mark >= 70 THEN 'Good'
                 WHEN mark >= 60 THEN 'Medium'
                 ELSE 'Fail'
               END;
  DBMS_OUTPUT.PUT_LINE(SQL%ROWCOUNT || ' rows updated');
END;
/
```
وماذا يطبع؟ ولو عكسنا الترتيب وبدأنا بـ `WHEN mark >= 60 THEN 'Medium'` أول شرط، وش يصير؟

**س5 (النشاط 5):** ما ناتج كل برنامج إذا أدخل المستخدم القيمة المذكورة؟
```sql
DECLARE
  v_s students%ROWTYPE;
BEGIN
  SELECT * INTO v_s FROM students WHERE name = '&n';
  DBMS_OUTPUT.PUT_LINE(v_s.id || ' ' || v_s.mark);
EXCEPTION
  WHEN NO_DATA_FOUND THEN DBMS_OUTPUT.PUT_LINE('not found');
  WHEN TOO_MANY_ROWS THEN DBMS_OUTPUT.PUT_LINE('too many');
END;
/
```
- أ) n = `ali`   ب) n = `sami`   ج) n = `omar`
- د) ماذا يحدث لو حذفنا قسم EXCEPTION وأدخلنا `sami`؟

**س6 (النشاط 6):** ما ناتج البرنامج؟ وكم سجل ينضاف إلى `t1`؟
```sql
DECLARE
  i NUMBER := 1;
  s NUMBER := 0;
BEGIN
  WHILE i <= 10 LOOP
    s := s + i;
    IF s > 20 THEN
      EXIT;
    END IF;
    INSERT INTO t1 VALUES (i, 'n' || s);
    i := i + 2;
  END LOOP;
  DBMS_OUTPUT.PUT_LINE('i=' || i || ' s=' || s);
END;
/
```

**س7 (النشاط 7):** في البرنامج التالي خطأين منطقيين (البرنامج يشتغل لكن الناتج غلط)، وخطأ ثالث يسبب error. حددها وصححها:
```sql
DECLARE
  CURSOR c IS SELECT id, mark FROM students;
  v_id   students.id%TYPE;
  v_mark students.mark%TYPE;
BEGIN
  LOOP
    FETCH c INTO v_id, v_mark;
    IF v_mark > 60 THEN
      UPDATE students SET result = 'pass' WHERE id = v_id;
    ELSE
      UPDATE students SET result = 'fail' WHERE id = v_id;
    END IF;
    EXIT WHEN c%NOTFOUND;
  END LOOP;
  CLOSE c;
END;
/
```

**س8 (النشاط 8):** بعد تنفيذ حل النشاط الثامن (500 / 300 / 200) على الجدول الأصلي:
- أ) اكتب جدول الرواتب الجديدة والزيادة لكل مدرس.
- ب) كم مجموع الزيادات؟
- ج) لو نفّذت البرنامج مرتين ورا بعض، وش راتب `belal` بعد المرة الثانية؟ ولماذا يتغير نوع الزيادة له؟
- د) الدليل يقول "أكثر من 8000" و "7999-6000". وين الثغرة في الشروط؟ وكيف تكتب الشرط بحيث ما يضيع أي راتب؟
