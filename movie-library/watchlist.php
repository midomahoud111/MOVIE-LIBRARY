<?php
include 'utilities.php';

check1();                                              // Protected page: redirects guests to login.php

$user_id = (int)$_SESSION['user_id'];                  // Current logged-in user's ID

// 1. Fetch user's saved movies joined with movie metadata and rating stats
$movieSql = 'SELECT m.*, w.added_at, '
          . 'ROUND(AVG(r.score), 1) AS avg_user, '
          . 'COUNT(r.id) AS votes, '
          . 'IF(COUNT(r.id) > 0, ROUND(AVG(r.score), 1), m.imdb_rating) AS shown '
          . 'FROM watchlist w '
          . 'JOIN movies m ON m.id = w.movie_id '     // Inner JOIN gets full details for each saved movie_id
          . 'LEFT JOIN ratings r ON r.movie_id = m.id '
          . 'WHERE w.user_id = ? '                     // Filter to current user only
          . 'GROUP BY m.id, w.added_at '               // Group by both non-aggregated columns
          . 'ORDER BY w.added_at DESC';                // Show most recently saved movies first

$stmt = $db->prepare($movieSql);
$stmt->bind_param('i', $user_id);
$stmt->execute();
$savedMovies = rows($stmt->get_result());
$stmt->close();

// 2. [NEW] Fetch user's saved TV series joined with series metadata and rating stats
$seriesSql = 'SELECT s.*, sw.added_at, '
           . 'ROUND(AVG(sr.score), 1) AS avg_user, '
           . 'COUNT(sr.id) AS votes, '
           . 'IF(COUNT(sr.id) > 0, ROUND(AVG(sr.score), 1), s.imdb_rating) AS shown '
           . 'FROM series_watchlist sw '
           . 'JOIN series s ON s.id = sw.series_id '   // Inner JOIN gets full details for each saved series_id
           . 'LEFT JOIN series_ratings sr ON sr.series_id = s.id '
           . 'WHERE sw.user_id = ? '                   // Filter to current user only
           . 'GROUP BY s.id, sw.added_at '
           . 'ORDER BY sw.added_at DESC';              // Show most recently saved series first

$stmt = $db->prepare($seriesSql);
$stmt->bind_param('i', $user_id);
$stmt->execute();
$savedSeries = rows($stmt->get_result());
$stmt->close();

$totalSaved = count($savedMovies) + count($savedSeries); // Combined count shown in main header

include 'includes/header.php';
?>
<link rel="stylesheet" href="css/watchlist.css">

<main class="watchlist-page">
  <section class="watchlist-header">
    <h1><?= e($_SESSION['username']) ?>'s Watchlist (<?= $totalSaved ?>)</h1>
    <div style="display: flex; flex-wrap: wrap; gap: 10px;">
      <a href="movies.php" class="btn-browse">+ Browse Movies</a>
      <a href="series.php" class="btn-browse">+ Browse Series</a> <!-- [NEW] Quick link to add series -->
    </div>
  </section>

  <?php if ($totalSaved === 0): ?>                     <!-- Empty state when neither movies nor series are saved -->
    <section class="watchlist-empty">
      <p>Your watchlist is currently empty.</p>
      <a href="movies.php">Explore movies</a> &middot; <a href="series.php">Explore series</a>
    </section>
  <?php else: ?>
    <!-- SAVED MOVIES SECTION -->
    <section class="watchlist-section" style="margin-bottom: 40px;">
      <h2>Saved Movies (<?= count($savedMovies) ?>)</h2>

      <?php if (empty($savedMovies)): ?>
        <p class="watchlist-empty">No movies saved yet. <a href="movies.php">Browse movies</a></p>
      <?php else: ?>
        <div class="watchlist-grid">
          <?php foreach ($savedMovies as $m): ?>
            <div class="watchlist-item">
              <?= card($m) ?>
              <form method="post" action="watchlist_toggle.php" class="remove-form">
                <input type="hidden" name="movie_id" value="<?= (int)$m['id'] ?>">
                <input type="hidden" name="action" value="remove">
                <input type="hidden" name="back" value="watchlist"> <!-- Redirect back to watchlist.php -->
                <button type="submit" class="btn-remove">Remove</button>
              </form>
            </div>
          <?php endforeach; ?>
        </div>

        <div class="watchlist-summary">
          <h3>Movies Overview</h3>
          <table class="watchlist-table">
            <thead>
              <tr>
                <th>Title</th>
                <th>Genre</th>
                <th>Year</th>
                <th>Rating</th>
                <th>Saved On</th>
                <th>Action</th>
              </tr>
            </thead>
            <tbody>
              <?php foreach ($savedMovies as $m): ?>
                <tr>
                  <td><a href="movie.php?id=<?= (int)$m['id'] ?>"><?= e($m['title']) ?></a></td>
                  <td><?= e($m['genre']) ?></td>
                  <td><?= (int)$m['release_year'] ?></td>
                  <td>&#9733; <?= e(number_format((float)$m['shown'], 1)) ?></td>
                  <td><?= e(date('Y-m-d', strtotime($m['added_at']))) ?></td> <!-- Format MySQL timestamp to YYYY-MM-DD -->
                  <td>
                    <form method="post" action="watchlist_toggle.php">
                      <input type="hidden" name="movie_id" value="<?= (int)$m['id'] ?>">
                      <input type="hidden" name="action" value="remove">
                      <input type="hidden" name="back" value="watchlist">
                      <button type="submit" class="btn-remove-sm">Remove</button>
                    </form>
                  </td>
                </tr>
              <?php endforeach; ?>
            </tbody>
          </table>
        </div>
      <?php endif; ?>
    </section>

    <!-- SAVED SERIES SECTION [NEW] -->
    <section class="watchlist-section">
      <h2>Saved Series (<?= count($savedSeries) ?>)</h2>

      <?php if (empty($savedSeries)): ?>
        <p class="watchlist-empty">No TV series saved yet. <a href="series.php">Browse series</a></p>
      <?php else: ?>
        <div class="watchlist-grid">
          <?php foreach ($savedSeries as $s): ?>
            <div class="watchlist-item">
              <?= series_card($s) ?>
              <form method="post" action="series_watchlist_toggle.php" class="remove-form">
                <input type="hidden" name="series_id" value="<?= (int)$s['id'] ?>">
                <input type="hidden" name="action" value="remove">
                <input type="hidden" name="back" value="watchlist">
                <button type="submit" class="btn-remove">Remove</button>
              </form>
            </div>
          <?php endforeach; ?>
        </div>

        <div class="watchlist-summary">
          <h3>Series Overview</h3>
          <table class="watchlist-table">
            <thead>
              <tr>
                <th>Title</th>
                <th>Genre</th>
                <th>Year</th>
                <th>Seasons &amp; Eps</th>
                <th>Rating</th>
                <th>Saved On</th>
                <th>Action</th>
              </tr>
            </thead>
            <tbody>
              <?php foreach ($savedSeries as $s): ?>
                <tr>
                  <td><a href="show.php?id=<?= (int)$s['id'] ?>"><?= e($s['title']) ?></a></td>
                  <td><?= e($s['genre']) ?></td>
                  <td><?= (int)$s['release_year'] ?></td>
                  <td><?= (int)$s['seasons'] ?>S &middot; <?= (int)$s['episodes'] ?>E</td>
                  <td>&#9733; <?= e(number_format((float)$s['shown'], 1)) ?></td>
                  <td><?= e(date('Y-m-d', strtotime($s['added_at']))) ?></td>
                  <td>
                    <form method="post" action="series_watchlist_toggle.php">
                      <input type="hidden" name="series_id" value="<?= (int)$s['id'] ?>">
                      <input type="hidden" name="action" value="remove">
                      <input type="hidden" name="back" value="watchlist">
                      <button type="submit" class="btn-remove-sm">Remove</button>
                    </form>
                  </td>
                </tr>
              <?php endforeach; ?>
            </tbody>
          </table>
        </div>
      <?php endif; ?>
    </section>
  <?php endif; ?>
</main>

<script src="js/watchlist.js"></script>
<?php include 'includes/footer.php'; ?>