<?php
//دا صندوق الادوات بتاع الموقع بدل ما كل صفحة تكتب كود الاتصال بالداتا بيز  بنحط سطر واحد بس فى اول الكود
//include 'utilities.php'; فى بداية كل صفحة ليها اتصال بالداتابيز
// ---------- 1. Database connection ----------
function dbconnect() {
    static $db = null;              
    if ($db !== null) {
        return $db;
    }

    // Local XAMPP settings دى هتتغير طبع لما نيجى نعمل host
    $host = 'localhost';
    $user = 'root';
    $pass = '';
    $name = 'movie_library';

    mysqli_report(MYSQLI_REPORT_OFF);
    $db = @new mysqli($host, $user, $pass, $name);
    if ($db->connect_errno) {
        die('Database connection failed. Check that MySQL is running and that '
          . 'the database "movie_library" was imported from schema.sql.');
    }
    $db->set_charset('utf8mb4');
    return $db;
}

//2.Session دى تعتبر ذاكرة الموقع بتفتكر انك سجلت دخول و بتتنقل بين الصفحات من غيرها كل صفحة هتنسى انك دخلتها
if (session_status() === PHP_SESSION_NONE) {
    session_start();
}

// connection for the page
$db = dbconnect();

//3.Helper functions

function e($text) { // هنا عشان لو المستخدم سجل دخول باسم كود خبيث زى<script>...</script> الكود هيشتغل عند الناس بتحول الرموز الخطيرة لنص عادى فالكلام يتعرض بدل ما يتنفذ
    return htmlspecialchars((string)$text, ENT_QUOTES, 'UTF-8');
}

// true when a user is logged in.
// login.php must set:  $_SESSION['user_id'] and $_SESSION['username']
function logged_in() {
    return isset($_SESSION['user_id']) && (int)$_SESSION['user_id'] > 0; //بتبص فى ال seccion لو فيها user id بترجع true لو لاء بترجع false 
}

// Protects a page that needs an account: if nobody is logged in
function check1() {
    if (!logged_in()) {
        header('Location: login.php');
        exit;
    }
}

// Turns a mysqli result into a plain array of rows.
// Usage: $latest = rows($stmt->get_result()); بتحول النتيجة لمصفوفة
function rows($res) {
    $out = array();
    if ($res) {
        while ($row = $res->fetch_assoc()) {
            $out[] = $row;
        }
    }
    return $out;
}

// Builds the HTML of one movie card (returns a string).
// Usage: echo card($m);
// $m needs: id, title- release_year- genre- poster- shown
// CSS classes for the front: movie-card- movie-poster- movie-info
// movie-title- movie-meta- movie-rating
function card($m) {
    $id     = (int)$m['id'];
    $poster = !empty($m['poster']) ? $m['poster'] : 'default.svg';
    $shown  = (isset($m['shown']) && $m['shown'] !== null && $m['shown'] !== '')
              ? number_format((float)$m['shown'], 1) : '-';

    $html  = '<a class="movie-card" href="movie.php?id=' . $id . '">';
    $html .= '<img class="movie-poster" src="images/posters/' . e($poster)
           . '" alt="' . e($m['title']) . '">';
    $html .= '<div class="movie-info">';
    $html .= '<h3 class="movie-title">' . e($m['title']) . '</h3>';
    $html .= '<p class="movie-meta">' . e($m['release_year']) . ' &middot; '
           . e($m['genre']) . '</p>';
    $html .= '<span class="movie-rating">&#9733; ' . e($shown) . '</span>';
    $html .= '</div>';
    $html .= '</a>';
    return $html;
}

//4.Base query for movies
function movie_select_sql() {
    return 'SELECT m.*, '
         . 'ROUND(AVG(r.score), 1) AS avg_user, '
         . 'COUNT(r.id) AS votes, '
         . 'IF(COUNT(r.id) > 0, ROUND(AVG(r.score), 1), m.imdb_rating) AS shown '
         . 'FROM movies m '
         . 'LEFT JOIN ratings r ON r.movie_id = m.id';
}
