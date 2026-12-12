
<?php
// The page that includes this file must load utilities.php first.
$username = $_SESSION['username'] ?? '';
$isLoggedIn = logged_in();
?>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="theme-color" content="#0b0d17">
    <title>Movie Library</title>
    <link rel="stylesheet" href="css/common.css">
</head>
<body>

<header class="site-header">
    <div class="header-container">
        <a href="index.php" class="logo" aria-label="Movie Library home">
            <span class="logo-mark" aria-hidden="true">▶</span>
            <span>Movie <strong>Library</strong></span>
        </a>

        <nav class="main-nav" aria-label="Main navigation">
            <a href="index.php">Home</a>
            <a href="movies.php">Movies</a>

            <?php if ($isLoggedIn): ?>
                <a href="watchlist.php">My Watchlist</a>
                <span class="welcome-user">
                    Welcome, <?= e($username) ?>
                </span>
                <a href="logout.php" class="nav-logout">Log Out</a>
            <?php else: ?>
                <a href="login.php">Login</a>
                <a href="register.php" class="nav-register">Register</a>
            <?php endif; ?>
        </nav>
    </div>
</header>
