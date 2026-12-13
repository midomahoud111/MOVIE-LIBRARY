<?php
include 'utilities.php';

// Safe aggregate helper so GROUP BY m.id works even when MySQL strict mode is enabled
function home_movies_sql($orderBy,$limit) {
    $limit = (int)$limit;
    return 'SELECT '
         . 'm.id, '
         . 'MAX(m.title) AS title, '
         . 'MAX(m.release_year) AS release_year, '
         . 'MAX(m.director) AS director, '
         . 'MAX(m.cast_main) AS cast_main, '
         . 'MAX(m.genre) AS genre, '
         . 'MAX(m.summary) AS summary, '
         . 'MAX(m.poster) AS poster, '
         . 'MAX(m.imdb_rating) AS imdb_rating, '
         . 'ROUND(AVG(r.score), 1) AS avg_user, '
         . 'COUNT(r.id) AS votes, '
         . 'IF(COUNT(r.id) > 0, ROUND(AVG(r.score), 1), MAX(m.imdb_rating)) AS shown '
         . 'FROM movies m '
         . 'LEFT JOIN ratings r ON r.movie_id = m.id '
         . 'GROUP BY m.id '
         . 'ORDER BY ' . $orderBy . ' '
         . 'LIMIT ' . $limit;
}

// Top 6 movies by effective rating (user average if rated, otherwise IMDb)
$topSql = home_movies_sql('shown DESC, imdb_rating DESC, m.id ASC', 6);
$topRes =$db->query($topSql);$topMovies = $topRes ? rows($topRes) : [];

// Latest 6 movies by release year
$latestSql = home_movies_sql('release_year DESC, m.id DESC', 6);
$latestRes =$db->query($latestSql);$latestMovies = $latestRes ? rows($latestRes) : [];

// Genre summary for the overview table
$genreSql = 'SELECT genre, COUNT(*) AS movie_count, ROUND(AVG(imdb_rating), 1) AS avg_imdb '
          . 'FROM movies GROUP BY genre ORDER BY movie_count DESC, genre ASC';
$genreRes =$db->query($genreSql);$genres = $genreRes ? rows($genreRes) : [];

// Featured spotlight movie for the right side of the hero
$spotlight = !empty($topMovies) ?$topMovies[0] : null;
$spotlightPoster = ($spotlight && !empty($spotlight['poster'])) ?$spotlight['poster'] : 'default.svg';
$spotlightRating = ($spotlight && isset($spotlight['shown']) &&$spotlight['shown'] !== '')
    ? number_format((float)$spotlight['shown'], 1)
    : 'N/A';

include 'includes/header.php';
?>
<link rel="stylesheet" href="css/home.css">

<main class="home-page">
  <section class="hero">
    <div class="hero-content">
      <!-- Logo at the start of the hero: "Egy" white, "Worse" very light purple -->
      <div class="site-logo">Egy<span>Worse</span></div>

      <p class="hero-date" id="current-date"><?= e(date('l, F j, Y')) ?></p>
      <h1>
        <?php if (logged_in()): ?>
          Welcome back, <?= e($_SESSION['username']) ?>
        <?php else: ?>
          Discover, Rate &amp; Track Great Cinema
        <?php endif; ?>
      </h1>
      <p class="hero-subtitle">Browse curated films, submit your 1–10 ratings, and build your personal watchlist.</p>

      <div class="hero-actions">
        <a href="movies.php" class="btn btn-primary">Browse All Movies</a>
        <a href="#top-rated" class="btn btn-secondary">Top Rated</a>
        <a href="#latest-releases" class="btn btn-secondary">Latest Releases</a>
        <a href="#genre-overview" class="btn btn-secondary">Genres Table</a>
      </div>
    </div>

    <?php if ($spotlight): ?>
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

  <section id="top-rated" class="home-section">
    <div class="section-header">
      <h2>Top Rated Movies</h2>
      <a href="movies.php?sort=rating">View all &rarr;</a>
    </div>
    <div class="movies-grid">
      <?php foreach ($topMovies as$m): ?>
        <?= card($m) ?>
      <?php endforeach; ?>
    </div>
  </section>

  <section id="latest-releases" class="home-section">
    <div class="section-header">
      <h2>Latest Releases</h2>
      <a href="movies.php?sort=year">View all &rarr;</a>
    </div>
    <div class="movies-grid">
      <?php foreach ($latestMovies as$m): ?>
        <?= card($m) ?>
      <?php endforeach; ?>
    </div>
  </section>

  <section id="genre-overview" class="home-section">
    <div class="section-header">
      <h2>Catalog by Genre</h2>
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
        <?php foreach ($genres as$g): ?>
          <tr>
            <td><?= e($g['genre']) ?></td>
            <td><?= (int)$g['movie_count'] ?></td>
            <td>&#9733; <?= e($g['avg_imdb']) ?></td>
            <td><a href="movies.php?genre=<?= urlencode($g['genre']) ?>">Filter <?= e($g['genre']) ?></a></td>
          </tr>
        <?php endforeach; ?>
      </tbody>
    </table>
  </section>
</main>

<script src="js/home.js"></script>
<?php include 'includes/footer.php'; ?>