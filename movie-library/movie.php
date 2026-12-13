<?php
include 'utilities.php';

$movie_id = (int)($_GET['id'] ?? 0);                   // Read and sanitize movie ID from query string (?id=...)
if ($movie_id <= 0) {                                  // Reject missing or non-positive IDs
    header('Location: movies.php');
    exit;
}

// Fetch movie details + aggregated community rating & vote count
$sql  = movie_select_sql() . ' WHERE m.id = ? GROUP BY m.id';
$stmt = $db->prepare($sql);
$stmt->bind_param('i', $movie_id);                     // Bind integer movie_id
$stmt->execute();
$movie = $stmt->get_result()->fetch_assoc();           // Fetch single movie row (or null if not found)
$stmt->close();

if (!$movie) {                                         // Redirect if ID does not exist in movies table
    header('Location: movies.php');
    exit;
}

$inWatchlist = false;                                  // Default state for guests or unsaved movies
$userScore   = 0;                                      // Default score (0 means user has not rated yet)

if (logged_in()) {                                     // Load user-specific watchlist & rating state if authenticated
    $user_id = (int)$_SESSION['user_id'];

    // Check if this movie is already in the user's watchlist
    $stmt = $db->prepare('SELECT id FROM watchlist WHERE user_id = ? AND movie_id = ?');
    $stmt->bind_param('ii', $user_id, $movie_id);
    $stmt->execute();
    $inWatchlist = (bool)$stmt->get_result()->fetch_assoc(); // True if a matching row exists
    $stmt->close();

    // Check if the user has already submitted a 1–10 score for this movie
    $stmt = $db->prepare('SELECT score FROM ratings WHERE user_id = ? AND movie_id = ?');
    $stmt->bind_param('ii', $user_id, $movie_id);
    $stmt->execute();
    $ratingRow = $stmt->get_result()->fetch_assoc();
    if ($ratingRow) {
        $userScore = (int)$ratingRow['score'];         // Pre-select user's previous rating in the dropdown
    }
    $stmt->close();
}

$poster = !empty($movie['poster']) ? $movie['poster'] : 'default.svg';
$isSeries = ($movie_id > 100);                         // Legacy format badge check

include 'includes/header.php';
?>
<link rel="stylesheet" href="css/movie.css">

<main class="movie-page">
  <div class="movie-nav">
    <a href="movies.php">&larr; Back to Catalog</a>
    <a href="#user-actions">Rate or Save &darr;</a>
  </div>

  <section class="movie-detail">
    <div class="poster-wrap">
      <img class="detail-poster" src="images/posters/<?= e($poster) ?>" alt="<?= e($movie['title']) ?>">
    </div>

    <div class="detail-info">
      <h1>
        <?= e($movie['title']) ?>
        <span class="release-year">(<?= (int)$movie['release_year'] ?>)</span>
        <span class="format-badge"><?= $isSeries ? 'TV Series' : 'Movie' ?></span>
      </h1>
      <p class="movie-summary"><?= e($movie['summary']) ?></p>

      <table class="movie-specs-table">
        <tbody>
          <tr>
            <th><?= $isSeries ? 'Creator / Director' : 'Director' ?></th>
            <td><?= e($movie['director']) ?></td>
          </tr>
          <tr>
            <th>Main Cast</th>
            <td><?= e($movie['cast_main']) ?></td>
          </tr>
          <tr>
            <th>Genre</th>
            <td><?= e($movie['genre']) ?></td>
          </tr>
          <tr>
            <th>IMDb Rating</th>
            <td>&#9733; <?= e($movie['imdb_rating']) ?> / 10</td>
          </tr>
          <tr>
            <th>Community Rating</th>
            <td>
              <?php if ((int)$movie['votes'] > 0): ?>
                &#9733; <?= e($movie['avg_user']) ?> / 10 (<?= (int)$movie['votes'] ?> votes)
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
      <!-- Card 1: Toggle Watchlist Form -->
      <div class="action-card">
        <h2>Watchlist</h2>
        <form method="post" action="watchlist_toggle.php" class="watchlist-form">
          <input type="hidden" name="movie_id" value="<?= $movie_id ?>">
          <input type="hidden" name="back" value="movie"> <!-- Tells watchlist_toggle.php to redirect back here -->
          <input type="hidden" name="action" value="<?= $inWatchlist ? 'remove' : 'add' ?>">
          <button type="submit" id="watchlist-btn" class="<?= $inWatchlist ? 'btn-remove' : 'btn-add' ?>">
            <?= $inWatchlist ? 'Remove from Watchlist' : '+ Add to Watchlist' ?>
          </button>
        </form>
      </div>

      <!-- Card 2: Submit / Update Rating Form -->
      <div class="action-card">
        <h2>Your Rating</h2>
        <form method="post" action="rate.php" class="rate-form">
          <input type="hidden" name="movie_id" value="<?= $movie_id ?>">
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
        <a href="login.php">Log in</a> or <a href="register.php">create an account</a> to rate this title or add it to your watchlist.
      </p>
    <?php endif; ?>
  </section>
</main>

<script src="js/movie.js"></script>
<?php include 'includes/footer.php'; ?>