<?php
$username = $_SESSION['username'] ?? '';               // Read logged-in username safely (empty string if guest)
$isLoggedIn = logged_in();                             // Boolean flag indicating active user session
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">                             <!-- Standard UTF-8 character encoding -->
    <meta name="viewport" content="width=device-width, initial-scale=1.0"> <!-- Responsive scaling on mobile screens -->
    <meta name="theme-color" content="#0b0d17">        <!-- Browser toolbar color matching dark theme -->
    <title>EgyWorse — Movie &amp; Series Library</title> <!-- Updated title reflecting both Movies and Series -->
    <link rel="stylesheet" href="css/common.css">      <!-- Global stylesheet loaded on every page -->
</head>
<body>

<header class="site-header">
    <div class="header-container">
        <a href="index.php" class="logo" aria-label="EgyWorse home">
            <span class="logo-mark" aria-hidden="true">▶</span> <!-- Brand play icon badge -->
            <span>Egy<strong>Worse</strong></span>     <!-- Brand wordmark -->
        </a>

        <nav class="main-nav" aria-label="Main navigation">
            <a href="index.php">Home</a>               <!-- Link to landing page -->
            <a href="movies.php">Movies</a>            <!-- Link to 100-movie catalog -->
            <a href="series.php">Series</a>            <!-- [NEW] Link to 50-series catalog -->

            <?php if ($isLoggedIn): ?>                 <!-- Authenticated user navigation links -->
                <a href="watchlist.php">My Watchlist</a> <!-- Link to combined Movies & Series watchlist -->
                <span class="welcome-user">
                    Welcome, <?= e($username) ?>       <!-- Escaped username greeting -->
                </span>
                <a href="logout.php" class="nav-logout">Log Out</a> <!-- Destroys session -->
            <?php else: ?>                             <!-- Guest visitor navigation links -->
                <a href="login.php">Login</a>          <!-- Link to login form -->
                <a href="register.php" class="nav-register">Register</a> <!-- Link to registration form -->
            <?php endif; ?>
        </nav>
    </div>
</header>