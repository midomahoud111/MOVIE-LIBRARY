# EgyWorse - We are beyond piracy, Every single idea is stolen.

## تشغيل المشروع على جهازك (XAMPP)

1. شغّل **Apache** و**MySQL** من XAMPP Control Panel.
2. اعمل Clone للمستودع **داخل** `C:\xampp\htdocs\` (فولدر اسمه `movie-library`).
3. افتح `http://localhost/phpmyadmin` وأنشئ قاعدة بيانات اسمها `movie_library`.
4. اختر القاعدة، تاب **Import**، واختار ملف `schema.sql`.
5. افتح `http://localhost/movie-library/` وسجّل حساب جديد.

> لازم تفتح الموقع من `http://localhost/...` ومش بالضغط مرتين على الملف.

## ملفات المشروع

MOVIE-LIBRARY/
├── movie-library/
│   ├── utilities.php                الاتصال بالداتابيز + الـ session + دوال مساعدة
│   ├── index.php                    الصفحة الرئيسية (أفلام ومسلسلات + Spotlight)
│   ├── movies.php                   كل الأفلام + بحث وفلترة وترتيب
│   ├── movie.php                    تفاصيل فيلم + التقييم + المفضلة
│   ├── series.php                   كل المسلسلات + بحث وفلترة وترتيب
│   ├── show.php                     تفاصيل مسلسل + التقييم + المفضلة
│   ├── watchlist.php                قائمة المستخدم (الأفلام والمسلسلات)
│   ├── login.php / register.php / logout.php
│   ├── rate.php / rate_series.php   حفظ تقييم الأفلام والمسلسلات
│   ├── watchlist_toggle.php         إضافة وحذف فيلم من المفضلة
│   ├── series_watchlist_toggle.php  إضافة وحذف مسلسل من المفضلة
│   ├── schema.sql                   الجداول + 100 فيلم و 50 مسلسل
│   ├── includes/                    header.php و footer.php
│   ├── css/                         common.css + ملفات تنسيق الصفحات
│   ├── js/                          ملف لكل صفحة
│   ├── images/posters/              بوسترات الأفلام والمسلسلات
│   └── README.md                    توثيق المشروع
├── .gitignore
└── README.md
