<?php
include 'utilities.php';

check1();                                              // Ensure user is logged in before modifying watchlist

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {           // Reject direct GET requests (prevents state changes via URL)
    header('Location: watchlist.php');
    exit;
}

$movie_id = (int)($_POST['movie_id'] ?? 0);            // Sanitize target movie ID
$action   = $_POST['action'] ?? '';                    // Expected values: 'add' or 'remove'
$back     = $_POST['back'] ?? '';                      // Expected values: 'movie' or 'watchlist'
$user_id  = (int)$_SESSION['user_id'];                 // Authenticated user ID from session

// Determine redirect destination after completing the database operation
if ($back === 'watchlist' || $movie_id <= 0) {
    $go = 'watchlist.php';
} else {
    $go = 'movie.php?id=' . $movie_id;
}

if ($movie_id > 0) {
    if ($action === 'add') {
        // INSERT IGNORE silently skips insertion if (user_id, movie_id) already exists (avoids duplicate key error)
        $stmt = $db->prepare('INSERT IGNORE INTO watchlist (user_id, movie_id) VALUES (?, ?)');
        $stmt->bind_param('ii', $user_id, $movie_id);
        $stmt->execute();
        $stmt->close();
    } elseif ($action === 'remove') {
        // Delete only the row matching both user_id and movie_id
        $stmt = $db->prepare('DELETE FROM watchlist WHERE user_id = ? AND movie_id = ?');
        $stmt->bind_param('ii', $user_id, $movie_id);
        $stmt->execute();
        $stmt->close();
    }
}

header('Location: ' . $go);                            // Post/Redirect/Get (PRG) pattern prevents duplicate form resubmission
exit;