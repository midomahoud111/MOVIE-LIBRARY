<?php
include 'utilities.php';

// top 6 movies by effective rating (user average if rated, otherwise IMDb)
$topSql = movie_select_sql()
        . ' GROUP BY m.id ORDER BY shown DESC, m.imdb_rating DESC LIMIT 6';
$topMovies = rows($db->query($topSql));

// latest 6 movies by release year
$latestSql = movie_select_sql()
           . ' GROUP BY m.id ORDER BY m.release_year DESC, m.id DESC LIMIT 6';
$latestMovies = rows($db->query($latestSql));

// genre summary for the overview table
$genreSql = 'SELECT genre, COUNT(*) AS movie_count, ROUND(AVG(imdb_rating), 1) AS avg_imdb '
          . 'FROM movies GROUP BY genre ORDER BY movie_count DESC, genre ASC';
$genres = rows($db->query($genreSql));

include 'includes/header.php';
?>
<link rel="stylesheet" href="css/home.css">

<main class="home-page">
  <section class="hero">
    <div class="hero-content">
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
  </section>

  <section id="top-rated" class="home-section">
    <div class="section-header">
      <h2>Top Rated Movies</h2>
      <a href="movies.php?sort=rating">View all &rarr;</a>
    </div>
    <div class="movies-grid">
      <?php foreach ($topMovies as $m): ?>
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
      <?php foreach ($latestMovies as $m): ?>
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
        <?php foreach ($genres as $g): ?>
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
