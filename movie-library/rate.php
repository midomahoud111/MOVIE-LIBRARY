<?php
include 'utilities.php';

check1();                                              // Require logged-in user

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {           // Only allow POST requests
    header('Location: movies.php');
    exit;
}

$movie_id = (int)($_POST['movie_id'] ?? 0);            // Sanitize movie ID
$score    = (int)($_POST['score'] ?? 0);               // Sanitize submitted 1–10 score
$user_id  = (int)$_SESSION['user_id'];                 // Current user's ID

if ($movie_id <= 0) {
    header('Location: movies.php');
    exit;
}

// Verify the movie actually exists before inserting a rating
$stmt = $db->prepare('SELECT id FROM movies WHERE id = ?');
$stmt->bind_param('i', $movie_id);
$stmt->execute();
$movie = $stmt->get_result()->fetch_assoc();
$stmt->close();

if (!$movie) {
    header('Location: movies.php');
    exit;
}

// Validate score range (1 to 10) on the server side (never trust HTML <select> alone)
if ($score >= 1 && $score <= 10) {
    // Upsert: inserts new rating, or updates existing score if UNIQUE(user_id, movie_id) already exists
    $stmt = $db->prepare(
        'INSERT INTO ratings (user_id, movie_id, score) VALUES (?, ?, ?) '
      . 'ON DUPLICATE KEY UPDATE score = ?'
    );
    $stmt->bind_param('iiii', $user_id, $movie_id, $score, $score); // 4 integers: user_id, movie_id, score, updated score
    $stmt->execute();
    $stmt->close();
}

header('Location: movie.php?id=' . $movie_id);         // Redirect back to movie detail page to show updated average
exit;