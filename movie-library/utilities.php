<?php
// ============================================================================
// 1. DATABASE CONNECTION (Singleton Pattern)
// ============================================================================
function dbconnect() {
    static $db = null;                                 // Static variable keeps one shared connection per request
    if ($db !== null) {                                // If already connected, reuse the existing mysqli object
        return $db;
    }

    $host = 'localhost';                               // MySQL server host (XAMPP default)
    $user = 'root';                                    // MySQL username
    $pass = '';                                        // MySQL password (empty by default on local XAMPP)
    $name = 'movie_library';                           // Database name imported from schema.sql

    mysqli_report(MYSQLI_REPORT_OFF);                  // Disable uncaught mysqli exceptions so we handle errors cleanly
    $db = @new mysqli($host, $user, $pass, $name);     // Open MySQL connection (@ suppresses raw PHP warning output)
    if ($db->connect_errno) {                          // Check if connection failed
        die('Database connection failed. Check that MySQL is running and that '
          . 'the database "' . htmlspecialchars($name, ENT_QUOTES, 'UTF-8')
          . '" was imported from schema.sql.');        // Stop execution with a clear setup message
    }
    $db->set_charset('utf8mb4');                       // Match database charset so international characters render properly
    return $db;                                        // Return active mysqli connection
}

// ============================================================================
// 2. SESSION INITIALIZATION & GLOBAL CONNECTION
// ============================================================================
if (session_status() === PHP_SESSION_NONE) {           // Start PHP session only if one is not already active
    session_start();                                   // Enables $_SESSION['user_id'] and $_SESSION['username'] across pages
}

$db = dbconnect();                                     // Initialize global $db handle for every page that includes utilities.php

// ============================================================================
// 3. SECURITY & HELPER FUNCTIONS
// ============================================================================

// Escapes output before rendering into HTML to prevent Cross-Site Scripting (XSS)
function e($text) {
    return htmlspecialchars((string)$text, ENT_QUOTES, 'UTF-8'); // Converts <, >, &, ", ' into safe HTML entities
}

// Checks whether a user is currently authenticated
function logged_in() {
    return isset($_SESSION['user_id']) && (int)$_SESSION['user_id'] > 0; // True only when a valid positive user_id is in session
}

// Route guard for protected pages/actions (watchlist, rating, toggle endpoints)
function check1() {
    if (!logged_in()) {                                // If visitor is not logged in
        header('Location: login.php');                 // Redirect browser to login page
        exit;                                          // Stop script execution immediately after redirect
    }
}

// Converts a mysqli_result object into a standard PHP indexed array of associative rows
function rows($res) {
    $out = array();                                    // Initialize empty result array
    if ($res) {                                        // Verify query succeeded and returned a result set
        while ($row = $res->fetch_assoc()) {           // Fetch each row as an associative array ['column' => value]
            $out[] = $row;                             // Append row to output list
        }
    }
    return $out;                                       // Return array of rows (empty array if no matches)
}

// ============================================================================
// 4. REUSABLE UI CARD BUILDERS (Movies & Series)
// ============================================================================

// Generates the HTML markup for a single Movie card
function card($m) {
    $id     = (int)$m['id'];                           // Cast ID to integer for safe URL building
    $poster = !empty($m['poster']) ? $m['poster'] : 'default.svg'; // Fallback to default.svg if poster is missing
    $shown  = (isset($m['shown']) && $m['shown'] !== null && $m['shown'] !== '')
              ? number_format((float)$m['shown'], 1) : '-'; // Format displayed rating to 1 decimal place (e.g., 8.5)

    $html  = '<a class="movie-card" href="movie.php?id=' . $id . '">'; // Clickable card linking to movie detail page
    $html .= '<img class="movie-poster" src="images/posters/' . e($poster)
           . '" alt="' . e($m['title']) . '">';        // Escaped poster path and alt text
    $html .= '<div class="movie-info">';               // Card text container
    $html .= '<h3 class="movie-title">' . e($m['title']) . '</h3>'; // Escaped movie title
    $html .= '<p class="movie-meta">' . e($m['release_year']) . ' &middot; '
           . e($m['genre']) . '</p>';                  // Release year and genre separated by middle dot
    $html .= '<span class="movie-rating">&#9733; ' . e($shown) . '</span>'; // Star icon + effective rating
    $html .= '</div>';                                 // Close .movie-info
    $html .= '</a>';                                   // Close .movie-card
    return $html;                                      // Return complete HTML string
}

// [NEW] Generates the HTML markup for a single TV Series card (links to show.php & displays Seasons/Episodes)
function series_card($s) {
    $id       = (int)$s['id'];                         // Cast series ID to integer
    $poster   = !empty($s['poster']) ? $s['poster'] : 'default.svg'; // Fallback poster if null/empty
    $shown    = (isset($s['shown']) && $s['shown'] !== null && $s['shown'] !== '')
                ? number_format((float)$s['shown'], 1) : '-'; // Format effective rating to 1 decimal place
    $seasons  = (int)$s['seasons'];                    // Total season count
    $episodes = (int)$s['episodes'];                   // Total episode count

    $html  = '<a class="movie-card" href="show.php?id=' . $id . '">'; // Reuses .movie-card CSS, links to show.php
    $html .= '<img class="movie-poster" src="images/posters/' . e($poster)
           . '" alt="' . e($s['title']) . '">';        // Escaped poster image
    $html .= '<div class="movie-info">';               // Card text wrapper
    $html .= '<h3 class="movie-title">' . e($s['title']) . '</h3>'; // Escaped series title
    $html .= '<p class="movie-meta">' . e($s['release_year']) . ' &middot; '
           . e($s['genre']) . '</p>';                  // Year and genre line
    $html .= '<p class="movie-meta">' . $seasons . ' '
           . ($seasons === 1 ? 'Season' : 'Seasons') . ' &middot; '
           . $episodes . ' Episodes</p>';              // Singular/plural "Season(s)" + total episode count
    $html .= '<span class="movie-rating">&#9733; ' . e($shown) . '</span>'; // Star icon + effective rating
    $html .= '</div>';                                 // Close .movie-info
    $html .= '</a>';                                   // Close .movie-card
    return $html;                                      // Return complete HTML string
}

// ============================================================================
// 5. BASE SQL SELECT QUERIES (Dynamic Community Rating Fallback)
// ============================================================================

// Base SELECT for movies: calculates user average, vote count, and fallback rating ("shown")
function movie_select_sql() {
    return 'SELECT m.*, '
         . 'ROUND(AVG(r.score), 1) AS avg_user, '      // Average of user scores rounded to 1 decimal
         . 'COUNT(r.id) AS votes, '                    // Total number of user votes for this movie
         . 'IF(COUNT(r.id) > 0, ROUND(AVG(r.score), 1), m.imdb_rating) AS shown ' // Use community avg if votes > 0, else IMDb rating
         . 'FROM movies m '
         . 'LEFT JOIN ratings r ON r.movie_id = m.id'; // LEFT JOIN ensures movies with 0 ratings still appear
}

// [NEW] Base SELECT for TV series: mirrors movie_select_sql() using series & series_ratings tables
function series_select_sql() {
    return 'SELECT s.*, '
         . 'ROUND(AVG(sr.score), 1) AS avg_user, '     // Average user score for the series
         . 'COUNT(sr.id) AS votes, '                   // Total number of user votes for the series
         . 'IF(COUNT(sr.id) > 0, ROUND(AVG(sr.score), 1), s.imdb_rating) AS shown ' // Show user avg when available, otherwise IMDb rating
         . 'FROM series s '
         . 'LEFT JOIN series_ratings sr ON sr.series_id = s.id'; // LEFT JOIN keeps unrated series in catalog results
}