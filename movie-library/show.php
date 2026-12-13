<?php
include 'utilities.php';

$series_id = (int)($_GET['id'] ?? 0);                  // Sanitize series ID from URL (?id=...)
if ($series_id <= 0) {                                 // Redirect invalid IDs back to series catalog
    header('Location: series.php');
    exit;
}

// Fetch series metadata + community average rating & vote count
$sql  = series_select_sql() . ' WHERE s.id = ? GROUP BY s.id';
$stmt = $db->prepare($sql);
$stmt->bind_param('i', $series_id);
$stmt->execute();
$show = $stmt->get_result()->fetch_assoc();
$stmt->close();

if (!$show) {                                          // Redirect if series does not exist
    header('Location: series.php');
    exit;
}

$inWatchlist = false;
$userScore   = 0;

if (logged_in()) {                                     // Load logged-in user's series watchlist & rating state
    $user_id = (int)$_SESSION['user_id'];

    // Check if series is already saved in series_watchlist
    $stmt = $db->prepare('SELECT id FROM series_watchlist WHERE user_id = ? AND series_id = ?');
    $stmt->bind_param('ii', $user_id, $series_id);
    $stmt->execute();
    $inWatchlist = (bool)$stmt->get_result()->fetch_assoc();
    $stmt->close();

    // Fetch existing user rating from series_ratings if present
    $stmt = $db->prepare('SELECT score FROM series_ratings WHERE user_id = ? AND series_id = ?');
    $stmt->bind_param('ii', $user_id, $series_id);
    $stmt->execute();
    $ratingRow = $stmt->get_result()->fetch_assoc();
    if ($ratingRow) {
        $userScore = (int)$ratingRow['score'];
    }
    $stmt->close();
}

$poster   = !empty($show['poster']) ? $show['poster'] : 'default.svg';
$seasons  = (int)$show['seasons'];                     // Cast seasons count to integer
$episodes = (int)$show['episodes'];                    // Cast episodes count to integer

include 'includes/header.php';
?>
<link rel="stylesheet" href="css/movie.css">           <!-- Reuses movie detail page layout styles -->

<main class="movie-page">
  <div class="movie-nav">
    <a href="series.php">&larr; Back to Series</a>
    <a href="#user-actions">Rate or Save &darr;</a>
  </div>

  <section class="movie-detail">
    <div class="poster-wrap">
      <img class="detail-poster" src="images/posters/<?= e($poster) ?>" alt="<?= e($show['title']) ?>">
    </div>

    <div class="detail-info">
      <h1>
        <?= e($show['title']) ?>
        <span class="release-year">(<?= (int)$show['release_year'] ?>)</span>
      </h1>
      <p class="movie-summary"><?= e($show['summary']) ?></p>

      <table class="movie-specs-table">
        <tbody>
          <tr>
            <th>Seasons</th>
            <td><?= $seasons ?> <?= $seasons === 1 ? 'Season' : 'Seasons' ?></td>
          </tr>
          <tr>
            <th>Episodes</th>
            <td><?= $episodes ?> Episodes</td>
          </tr>
          <tr>
            <th>Creator</th>
            <td><?= e($show['creator']) ?></td>
          </tr>
          <tr>
            <th>Main Cast</th>
            <td><?= e($show['cast_main']) ?></td>
          </tr>
          <tr>
            <th>Genre</th>
            <td><?= e($show['genre']) ?></td>
          </tr>
          <tr>
            <th>IMDb Rating</th>
            <td>&#9733; <?= e($show['imdb_rating']) ?> / 10</td>
          </tr>
          <tr>
            <th>Community Rating</th>
            <td>
              <?php if ((int)$show['votes'] > 0): ?>
                &#9733; <?= e($show['avg_user']) ?> / 10 (<?= (int)$show['votes'] ?> votes)
              <?php else: ?>
                No user votes yet
              <?php endif; ?>
            </td>
          </tr>
        </tbody>
      </table>
    </div>
  </section>

  <section id="user-actions" class="movie-actions">
    <?php if (logged_in()): ?>
      <!-- Watchlist form posts to series_watchlist_toggle.php -->
      <div class="action-card">
        <h2>Watchlist</h2>
        <form method="post" action="series_watchlist_toggle.php" class="watchlist-form">
          <input type="hidden" name="series_id" value="<?= $series_id ?>">
          <input type="hidden" name="back" value="show"> <!-- Redirects back to show.php after toggle -->
          <input type="hidden" name="action" value="<?= $inWatchlist ? 'remove' : 'add' ?>">
          <button type="submit" id="watchlist-btn" class="<?= $inWatchlist ? 'btn-remove' : 'btn-add' ?>">
            <?= $inWatchlist ? 'Remove from Watchlist' : '+ Add to Watchlist' ?>
          </button>
        </form>
      </div>

      <!-- Rating form posts to rate_series.php -->
      <div class="action-card">
        <h2>Your Rating</h2>
        <form method="post" action="rate_series.php" class="rate-form">
          <input type="hidden" name="series_id" value="<?= $series_id ?>">
          <label for="score">Score (1–10):</label>
          <select name="score" id="score" required>
            <?php for ($i = 1; $i <= 10; $i++): ?>
              <option value="<?= $i ?>" <?= $userScore === $i ? 'selected' : '' ?>>
                <?= $i ?> / 10
              </option>
            <?php endfor; ?>
          </select>
          <button type="submit" id="rate-btn">
            <?= $userScore > 0 ? 'Update Rating' : 'Submit Rating' ?>
          </button>
        </form>
      </div>
    <?php else: ?>
      <p class="login-prompt">
        <a href="login.php">Log in</a> or <a href="register.php">create an account</a> to rate this series or add it to your watchlist.
      </p>
    <?php endif; ?>
  </section>
</main>

<script src="js/movie.js"></script>
<?php include 'includes/footer.php'; ?>