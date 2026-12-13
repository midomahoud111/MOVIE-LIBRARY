<?php
include 'utilities.php';

check1();                                              // Require active login session

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {           // Only accept POST form submissions
    header('Location: watchlist.php');
    exit;
}

$series_id = (int)($_POST['series_id'] ?? 0);          // Sanitize target series ID
$action    = $_POST['action'] ?? '';                   // 'add' or 'remove'
$back      = $_POST['back'] ?? '';                     // 'show' or 'watchlist'
$user_id   = (int)$_SESSION['user_id'];                // Current user's ID

// Redirect back to either watchlist.php or the specific show.php page
if ($back === 'watchlist' || $series_id <= 0) {
    $go = 'watchlist.php';
} else {
    $go = 'show.php?id=' . $series_id;
}

if ($series_id > 0) {
    if ($action === 'add') {
        // INSERT IGNORE relies on UNIQUE(user_id, series_id) in schema.sql to prevent duplicates safely
        $stmt = $db->prepare('INSERT IGNORE INTO series_watchlist (user_id, series_id) VALUES (?, ?)');
        $stmt->bind_param('ii', $user_id, $series_id);
        $stmt->execute();
        $stmt->close();
    } elseif ($action === 'remove') {
        // Remove series from the user's series_watchlist table
        $stmt = $db->prepare('DELETE FROM series_watchlist WHERE user_id = ? AND series_id = ?');
        $stmt->bind_param('ii', $user_id, $series_id);
        $stmt->execute();
        $stmt->close();
    }
}

header('Location: ' . $go);                            // Redirect using PRG pattern
exit;