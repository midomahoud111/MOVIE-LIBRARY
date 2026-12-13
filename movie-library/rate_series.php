<?php
include 'utilities.php';

check1();                                              // Require logged-in user

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {           // Only accept POST submissions
    header('Location: series.php');
    exit;
}

$series_id = (int)($_POST['series_id'] ?? 0);          // Sanitize series ID
$score     = (int)($_POST['score'] ?? 0);              // Sanitize score
$user_id   = (int)$_SESSION['user_id'];                // Current user's ID

if ($series_id <= 0) {
    header('Location: series.php');
    exit;
}

// Verify that series_id exists in the series table before saving a rating
$stmt = $db->prepare('SELECT id FROM series WHERE id = ?');
$stmt->bind_param('i', $series_id);
$stmt->execute();
$show = $stmt->get_result()->fetch_assoc();
$stmt->close();

if (!$show) {
    header('Location: series.php');
    exit;
}

// Server-side range validation (1–10)
if ($score >= 1 && $score <= 10) {
    // Upsert into series_ratings using UNIQUE(user_id, series_id) constraint
    $stmt = $db->prepare(
        'INSERT INTO series_ratings (user_id, series_id, score) VALUES (?, ?, ?) '
      . 'ON DUPLICATE KEY UPDATE score = ?'
    );
    $stmt->bind_param('iiii', $user_id, $series_id, $score, $score);
    $stmt->execute();
    $stmt->close();
}

header('Location: show.php?id=' . $series_id);         // Redirect back to show.php via PRG pattern
exit;