<?php
$username = $_SESSION['username'] ?? '';
$isLoggedIn = logged_in();
?>

<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Movie Library</title>

    <link rel="stylesheet" href="css/common.css">
</head>

<body>

<header class="site-header">

    <div class="header-container">

        <a href="index.php" class="logo">
            Movie Library
        </a>

        <nav class="main-nav">

            <a href="index.php">Home</a>

            <a href="movies.php">Movies</a>

            <?php if ($isLoggedIn): ?>

                <a href="watchlist.php">My Watchlist</a>

                <span class="welcome-user">
                    Welcome, <?= e($username) ?>
                </span>

                <a href="logout.php">Log Out</a>

            <?php else: ?>

                <a href="login.php">Login</a>

                <a href="register.php">Register</a>

            <?php endif; ?>

        </nav>

    </div>

</header>
