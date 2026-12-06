# Reelhouse - Movie Library

موقع مكتبة أفلام (مشروع كورس Web Development). فيه تسجيل حساب، عرض الأفلام، بحث وفلترة وترتيب، تفاصيل الفيلم، تقييم من 10، وقائمة مفضلة لكل مستخدم.

**التقنيات:** HTML, CSS, JavaScript, PHP (mysqli), MySQL.

## تشغيل المشروع على جهازك (XAMPP)

1. شغّل **Apache** و**MySQL** من XAMPP Control Panel.
2. اعمل Clone للمستودع **داخل** `C:\xampp\htdocs\` (فولدر اسمه `movie-library`).
3. افتح `http://localhost/phpmyadmin` وأنشئ قاعدة بيانات اسمها `movie_library`.
4. اختر القاعدة، تاب **Import**، واختار ملف `schema.sql`.
5. افتح `http://localhost/movie-library/` وسجّل حساب جديد.

> لازم تفتح الموقع من `http://localhost/...` ومش بالضغط مرتين على الملف.

## ملفات المشروع

```
movie-library/
├── utilities.php          الاتصال بالداتابيز + الـ session + دوال مساعدة
├── index.php              الصفحة الرئيسية
├── movies.php             كل الأفلام + بحث وفلترة وترتيب
├── movie.php              تفاصيل فيلم + التقييم + المفضلة
├── watchlist.php          قائمة المستخدم
├── login.php / register.php / logout.php
├── rate.php               حفظ التقييم
├── watchlist_toggle.php   إضافة وحذف من المفضلة
├── schema.sql             الجداول و20 فيلم
├── includes/              header.php و footer.php
├── css/                   common.css + ملف لكل صفحة
├── js/                    ملف لكل صفحة
└── images/posters/        البوسترات
```

## الفريق

| الدور | الاسم |
|---|---|
| القائد (باك إند + داتابيز) | |
| باك إند 2 | |
| باك إند 3 | |
| فرونت 1 | |
| فرونت 2 | |

قواعد الشغل وتقسيم الملفات في [CONVENTIONS.md](CONVENTIONS.md).
