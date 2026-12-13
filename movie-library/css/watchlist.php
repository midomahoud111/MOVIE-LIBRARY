<?php
include 'utilities.php';

// Redirect to login.php if not logged in
check1();

$user_id = (int)$_SESSION['user_id'];

$sql = 'SELECT m.*, w.added_at, '
     . 'ROUND(AVG(r.score), 1) AS avg_user, '
     . 'COUNT(r.id) AS votes, '
     . 'IF(COUNT(r.id) > 0, ROUND(AVG(r.score), 1), m.imdb_rating) AS shown '
     . 'FROM watchlist w '
     . 'JOIN movies m ON m.id = w.movie_id '
     . 'LEFT JOIN ratings r ON r.movie_id = m.id '
     . 'WHERE w.user_id = ? '
     . 'GROUP BY m.id, w.added_at '
     . 'ORDER BY w.added_at DESC';

$stmt = $db->prepare($sql);
$stmt->bind_param('i', $user_id);
$stmt->execute();
$savedMovies = rows($stmt->get_result());
$stmt->close();

include 'includes/header.php';
?>
<link rel="stylesheet" href="css/watchlist.css">

<main class="watchlist-page">
  <section class="watchlist-header">
    <h1><?= e($_SESSION['username']) ?>'s Watchlist (<?= count($savedMovies) ?>)</h1>
    <a href="movies.php" class="btn-browse">+ Browse More Movies</a>
  </section>

  <?php if (empty($savedMovies)): ?>
    <section class="watchlist-empty">
      <p>Your watchlist is currently empty.</p>
      <a href="movies.php">Explore movies to save</a>
    </section>
  <?php else: ?>
    <section class="watchlist-grid">
      <?php foreach ($savedMovies as $m): ?>
        <div class="watchlist-item">
          <?= card($m) ?>
          <form method="post" action="watchlist_toggle.php" class="remove-form">
            <input type="hidden" name="movie_id" value="<?= (int)$m['id'] ?>">
            <input type="hidden" name="action" value="remove">
            <input type="hidden" name="back" value="watchlist">
            <button type="submit" class="btn-remove">Remove</button>
          </form>
        </div>
      <?php endforeach; ?>
    </section>

    <section class="watchlist-summary">
      <h2>Saved List Overview</h2>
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
              <td><?= e(date('Y-m-d', strtotime($m['added_at']))) ?></td>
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
    </section>
  <?php endif; ?>
</main>

<script src="js/watchlist.js"></script>
<?php include 'includes/footer.php'; ?>
