# قواعد الشغل في الفريق

## 0. الملفات فاضية في البداية

كل ملفات الكود فاضية. النسخة الكاملة الشغالة مع القائد، وهو بيسلّم كل واحد محتوى ملفاته. بعد ما تستلم: الصق المحتوى في ملفك، واقرأه، وشغّله، وبعدها طوّره.

**ترتيب الملء (لأن الموقع مش هيشتغل قبل ما الأساسيات تتملي):**

1. القائد: `schema.sql` و`utilities.php`.
2. فرونت 1: `includes/header.php` و`includes/footer.php` و`css/common.css`.
3. باقي الملفات، كل واحد ملفاته.

## 1. مين يمسك إيه

| الدور | الملفات |
|---|---|
| القائد | `schema.sql`, `utilities.php`, `login.php`, `register.php`, `logout.php` (منطقة A), الاستضافة, الدمج |
| باك إند 2 | `movies.php` كاملة + `css/movies.css` + `js/movies.js`, ومنطقة A في `index.php` و`movie.php` |
| باك إند 3 | `watchlist.php` كاملة + `css/watchlist.css` + `js/watchlist.js`, و`rate.php` و`watchlist_toggle.php` |
| فرونت 1 | `includes/header.php`, `includes/footer.php`, `css/common.css`, `css/home.css`, `js/home.js`, `css/movie.css`, `js/movie.js`, ومنطقة B في `index.php` و`movie.php` |
| فرونت 2 | `css/login.css`, `js/login.js`, `css/register.css`, `js/register.js`, ومنطقة B في `login.php` و`register.php`, وفولدر `images/` |

**ممنوع تعدّل في ملف مش بتاعك** إلا بعد ما تقول لصاحبه في الجروب.

## 2. منطقة A ومنطقة B

في `index.php` و`movie.php` و`login.php` و`register.php`:

- **منطقة A:** من أول الملف لحد السطر `include 'includes/header.php';` (كود PHP والداتابيز، للباك إند).
- **منطقة B:** من السطر ده لآخر الملف (الـ HTML، للفرونت).

الباك إند يخلّص منطقة A ويكتب في الجروب **سلّمت**، وبعدها ما يلمسش الملف. لو محتاج تعديل بعد كده يطلبه من الفرونت.

## 3. العقد بين الباك إند والفرونت

المتغيرات اللي منطقة A تجهزها:

| الصفحة | المتغيرات |
|---|---|
| `index.php` | `$latest` (6), `$top` (5), `$suggested` (4) |
| `movie.php` | `$m`, `$id`, `$myRating` (0 = لسه ما قيّمش), `$inList` (true/false) |
| `login.php` | `$error` |
| `register.php` | `$errors` (مصفوفة) |

كل فيلم مصفوفة فيها: `id`, `title`, `release_year`, `director`, `cast_main`, `genre`, `summary`, `poster`, `imdb_rating`, `avg_user`, `votes`, `shown`. الكارت بيتعرض بـ `echo card($m);`.

الدوال الجاهزة في `utilities.php`: `e($text)`, `logged_in()`, `check1()`, `card($m)`, `rows($res)`.

حقول الفورمات (أي تغيير فيها لازم يتبلّغ):

- `login.php`: `email`, `password`, وزر الإرسال اسمه `login`.
- `register.php`: `username`, `email`, `password`, `confirm`, وزر الإرسال اسمه `register`.
- `rate.php`: `movie_id`, `score` (من 1 إلى 10).
- `watchlist_toggle.php`: `movie_id`, `action` (`add` أو `remove`), `back` (`movie` أو `watchlist`).

عناصر الـ JS (`id` أو `name`):

- تسجيل الدخول: `email`, `password`, `js-error`.
- إنشاء حساب: `username`, `email`, `password`, `confirm`, `strength`, `js-error`.
- Home: `today`, والكلاس `slide`.
- Movies: `filter-form`.
- تفاصيل فيلم: `score`, `rate-label`, `rate-error`.

## 4. قواعد الكود

- كل صفحة PHP تبدأ بـ `include 'utilities.php';`
- أي نص من المستخدم داخل SQL يتبعت بـ `prepare` و`bind_param`. الأرقام تتحول بـ `(int)`.
- أي نص بيتعرض في الصفحة يتلف بـ `e()`.
- الباسورد: `password_hash` عند التسجيل و`password_verify` عند الدخول.
- كل صفحة ليها ملف CSS وملف JS خاصين بيها، ولازم يكونوا مستخدمين فعلًا.
- الملفات تتحفظ بترميز **UTF-8 بدون BOM**.

## 5. الشغل على GitHub

1. **Fetch ثم Pull origin** قبل ما تبدأ في كل مرة.
2. عدّل **ملفاتك بس**.
3. **Commit** برسالة بالشكل: `اسمك: اللي عملته` (مثال: `سلمى: ظبطت النافبار`).
4. **Push origin**.
5. لو ظهر Conflict: ماتحلّوش لوحدك، ابعتوا للقائد.

## 6. بيانات الاستضافة

دالة `dbconnect()` في `utilities.php` فيها إعدادات XAMPP المحلية. **ماتكتبوش بيانات الاستضافة الحقيقية في المستودع.** القائد بس بيعدّلها على نسخة الاستضافة عند الرفع.

## 7. طلب حاجة من زميل

اكتب في الجروب:

> @الاسم محتاج منك: (الشيء بالظبط) · قبل: (اليوم والساعة) · عشان: (إيه اللي هيقف عندي من غيره)
