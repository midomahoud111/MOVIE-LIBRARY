<?php
include 'utilities.php';
//بتضيف الفيلم للمفضلة او بتشيله منها
//بتتاكد انه مسجل دخول
check1();
if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    header('Location: watchlist.php');
    exit;
}
$movie_id = (int)($_POST['movie_id'] ?? 0);
$action   = $_POST['action'] ?? '';   // add او remove
$back     = $_POST['back'] ?? '';     // movie او watchlist
$user_id  = (int)$_SESSION['user_id'];

// Where to go then
if ($back === 'watchlist' || $movie_id <= 0) {
    $go = 'watchlist.php';
} else {
    $go = 'movie.php?id=' . $movie_id;
}

if ($movie_id > 0) {
    if ($action === 'add') {
        // INSERT IGNORE عشان لو الفيلم موجود قبل كدا (UNIQUE) مايطلعش error
        $stmt = $db->prepare('INSERT IGNORE INTO watchlist (user_id, movie_id) VALUES (?, ?)');
        $stmt->bind_param('ii', $user_id, $movie_id);
        $stmt->execute();
        $stmt->close();
    } elseif ($action === 'remove') {
        $stmt = $db->prepare('DELETE FROM watchlist WHERE user_id = ? AND movie_id = ?');
        $stmt->bind_param('ii', $user_id, $movie_id);
        $stmt->execute();
        $stmt->close();
    }
}
header('Location: ' . $go);
exit;
