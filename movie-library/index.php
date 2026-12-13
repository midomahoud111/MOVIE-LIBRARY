<?php
include 'utilities.php';                               // Load DB connection, session, and helper functions

// Builds a strict-SQL-safe query for top/latest movies on the home page
function home_movies_sql($orderBy, $limit) {
    $limit = (int)$limit;                              // Cast limit to int to prevent SQL injection
    return 'SELECT '
         . 'm.id, '                                    // Grouped primary key
         . 'MAX(m.title) AS title, '                   // MAX() satisfies MySQL ONLY_FULL_GROUP_BY mode
         . 'MAX(m.release_year) AS release_year, '
         . 'MAX(m.director) AS director, '
         . 'MAX(m.cast_main) AS cast_main, '
         . 'MAX(m.genre) AS genre, '
         . 'MAX(m.summary) AS summary, '
         . 'MAX(m.poster) AS poster, '
         . 'MAX(m.imdb_rating) AS imdb_rating, '
         . 'ROUND(AVG(r.score), 1) AS avg_user, '      // Average community rating
         . 'COUNT(r.id) AS votes, '                    // Number of user votes
         . 'IF(COUNT(r.id) > 0, ROUND(AVG(r.score), 1), MAX(m.imdb_rating)) AS shown ' // Community avg or IMDb fallback
         . 'FROM movies m '
         . 'LEFT JOIN ratings r ON r.movie_id = m.id '
         . 'GROUP BY m.id '                            // Aggregate ratings per movie
         . 'ORDER BY ' . $orderBy . ' '                // Dynamic sort order passed by caller
         . 'LIMIT ' . $limit;                          // Restrict number of cards returned
}

// [NEW] Builds the equivalent home-page query for the Top Rated Series section
function home_series_sql($orderBy, $limit) {
    $limit = (int)$limit;                              // Sanitize limit as integer
    return 'SELECT '
         . 's.id, '
         . 'MAX(s.title) AS title, '                   // MAX() ensures compatibility with ONLY_FULL_GROUP_BY
         . 'MAX(s.release_year) AS release_year, '
         . 'MAX(s.seasons) AS seasons, '               // Needed by series_card() to display season count
         . 'MAX(s.episodes) AS episodes, '             // Needed by series_card() to display episode count
         . 'MAX(s.creator) AS creator, '
         . 'MAX(s.cast_main) AS cast_main, '
         . 'MAX(s.genre) AS genre, '
         . 'MAX(s.summary) AS summary, '
         . 'MAX(s.poster) AS poster, '
         . 'MAX(s.imdb_rating) AS imdb_rating, '
         . 'ROUND(AVG(sr.score), 1) AS avg_user, '     // Community rating average
         . 'COUNT(sr.id) AS votes, '                   // Community vote count
         . 'IF(COUNT(sr.id) > 0, ROUND(AVG(sr.score), 1), MAX(s.imdb_rating)) AS shown ' // Effective displayed rating
         . 'FROM series s '
         . 'LEFT JOIN series_ratings sr ON sr.series_id = s.id '
         . 'GROUP BY s.id '                            // Aggregate ratings per series
         . 'ORDER BY ' . $orderBy . ' '
         . 'LIMIT ' . $limit;
}

// Fetch 6 top-rated movies, 6 newest movies, and 6 top-rated TV series
$topMovies = rows($db->query(home_movies_sql('shown DESC, imdb_rating DESC, m.id ASC', 6)));
$latestMovies = rows($db->query(home_movies_sql('release_year DESC, m.id DESC', 6)));
$topSeries = rows($db->query(home_series_sql('shown DESC, imdb_rating DESC, s.id ASC', 6)));

// Aggregate movie count and average IMDb score per genre for the overview table
$genreSql = 'SELECT genre, COUNT(*) AS movie_count, ROUND(AVG(imdb_rating), 1) AS avg_imdb '
          . 'FROM movies GROUP BY genre ORDER BY movie_count DESC, genre ASC';
$genres = rows($db->query($genreSql));

// Pick the #1 highest-rated movie as the Hero Spotlight card
$spotlight = !empty($topMovies) ? $topMovies[0] : null;
$spotlightPoster = ($spotlight && !empty($spotlight['poster'])) ? $spotlight['poster'] : 'default.svg';
$spotlightRating = ($spotlight && isset($spotlight['shown']) && $spotlight['shown'] !== '')
    ? number_format((float)$spotlight['shown'], 1)
    : 'N/A';

include 'includes/header.php';                         // Render top HTML structure and navbar
?>
<link rel="stylesheet" href="css/home.css">            <!-- Page-specific home styles -->

<main class="home-page">
  <section class="hero">
    <div class="hero-content">
      <div class="site-logo">Egy<span>Worse</span></div>

      <p class="hero-date" id="current-date"><?= e(date('l, F j, Y')) ?></p> <!-- Current formatted server date -->
      <h1>
        <?php if (logged_in()): ?>
          Welcome back, <?= e($_SESSION['username']) ?> <!-- Personalized greeting when logged in -->
        <?php else: ?>
          Discover, Rate &amp; Track Movies &amp; Series <!-- Default headline for visitors -->
        <?php endif; ?>
      </h1>
      <p class="hero-subtitle">Browse 100 movies and 50 TV series, submit 1–10 ratings, and build your watchlists.</p>

      <div class="hero-actions">
        <a href="movies.php" class="btn btn-primary">Browse Movies (100)</a>
        <a href="series.php" class="btn btn-secondary">Browse Series (50)</a> <!-- [NEW] Direct CTA to series catalog -->
        <a href="#top-rated" class="btn btn-secondary">Top Movies</a>
        <a href="#top-series" class="btn btn-secondary">Top Series</a>       <!-- [NEW] Smooth scroll to Top Series -->
      </div>
    </div>

    <?php if ($spotlight): ?>                          <!-- Render spotlight card only if movies exist in DB -->
      <a class="hero-spotlight" href="movie.php?id=<?= (int)$spotlight['id'] ?>" aria-label="Spotlight: <?= e($spotlight['title']) ?>">
        <div class="spotlight-badge">&#9733; <?= e($spotlightRating) ?> Spotlight</div>
        <img src="images/posters/<?= e($spotlightPoster) ?>" alt="<?= e($spotlight['title']) ?>">
        <div class="spotlight-caption">
          <span class="spotlight-tag"><?= e($spotlight['genre']) ?> &middot; <?= e($spotlight['release_year']) ?></span>
          <strong><?= e($spotlight['title']) ?></strong>
        </div>
      </a>
    <?php endif; ?>
  </section>

  <!-- Section 1: Top Rated Movies -->
  <section id="top-rated" class="home-section">
    <div class="section-header">
      <h2>Top Rated Movies</h2>
      <a href="movies.php?sort=rating">View all &rarr;</a>
    </div>
    <div class="movies-grid">
      <?php foreach ($topMovies as $m): ?>
        <?= card($m) ?>                                <!-- Render each movie card via utilities.php -->
      <?php endforeach; ?>
    </div>
  </section>

  <!-- Section 2: Latest Movies -->
  <section id="latest-releases" class="home-section">
    <div class="section-header">
      <h2>Latest Movies</h2>
      <a href="movies.php?sort=year">View all &rarr;</a>
    </div>
    <div class="movies-grid">
      <?php foreach ($latestMovies as $m): ?>
        <?= card($m) ?>                                <!-- Render each latest movie card -->
      <?php endforeach; ?>
    </div>
  </section>

  <!-- Section 3 [NEW]: Top Rated TV Series -->
  <section id="top-series" class="home-section">
    <div class="section-header">
      <h2>Top Rated Series</h2>
      <a href="series.php?sort=rating">View all &rarr;</a>
    </div>
    <div class="movies-grid">
      <?php foreach ($topSeries as $s): ?>
        <?= series_card($s) ?>                         <!-- Render each series card with seasons/episodes -->
      <?php endforeach; ?>
    </div>
  </section>

  <!-- Section 4: Genre Statistics Table -->
  <section id="genre-overview" class="home-section">
    <div class="section-header">
      <h2>Movies by Genre</h2>
    </div>
    <table class="genre-table">
      <thead>
        <tr>
          <th>Genre</th>
          <th>Total Films</th>
          <th>Avg. IMDb Rating</th>
          <th>Explore</th>
        </tr>
      </thead>
      <tbody>
        <?php foreach ($genres as $g): ?>
          <tr>
            <td><?= e($g['genre']) ?></td>
            <td><?= (int)$g['movie_count'] ?></td>
            <td>&#9733; <?= e($g['avg_imdb']) ?></td>
            <td><a href="movies.php?genre=<?= urlencode($g['genre']) ?>">Filter <?= e($g['genre']) ?></a></td> <!-- urlencode() safely encodes spaces/symbols in URL -->
          </tr>
        <?php endforeach; ?>
      </tbody>
    </table>
  </section>
</main>

<script src="js/home.js"></script>
<?php include 'includes/footer.php'; ?>