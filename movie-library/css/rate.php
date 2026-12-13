<?php
include 'utilities.php';
// بتستقبل التقييم من صفحة الفيلم وتحفظه وترجع تانى للفيلم
// لازم يكون مسجل دخول، لو لاء check1 بتبعته لصفحة login
check1();

// الصفحة بتستقبل POST بس، لو حد فتحها من اللينك يرجع لصفحة الأفلام
if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    header('Location: movies.php');
    exit;
}
$movie_id = (int)($_POST['movie_id'] ?? 0);
$score    = (int)($_POST['score'] ?? 0);
$user_id  = (int)$_SESSION['user_id'];

if ($movie_id <= 0) {
    header('Location: movies.php');
    exit;
}
// بيتاكد ان الفيلم موجود
$stmt = $db->prepare('SELECT id FROM movies WHERE id = ?');
$stmt->bind_param('i', $movie_id);
$stmt->execute();
$movie = $stmt->get_result()->fetch_assoc();
$stmt->close();

if (!$movie) {
    header('Location: movies.php');
    exit;
}
// التقييم لازم يكون من 1 لـ 10
if ($score >= 1 && $score <= 10) {
    // لو المستخدم قيّم الفيلم قبل كدا بنعدل التقييم القديم
    $stmt = $db->prepare(
        'INSERT INTO ratings (user_id, movie_id, score) VALUES (?, ?, ?) '
      . 'ON DUPLICATE KEY UPDATE score = ?'
    );
    $stmt->bind_param('iiii', $user_id, $movie_id, $score, $score);
    $stmt->execute();
    $stmt->close();
}
// Back
header('Location: movie.php?id=' . $movie_id);
exit;
