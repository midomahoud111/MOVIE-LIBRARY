<?php
include 'utilities.php';                               // Load DB, session, and helper functions

// Read GET filter parameters for TV series
$search = trim($_GET['q'] ?? '');                      // Search query (title, creator, or cast)
$genre  = trim($_GET['genre'] ?? '');                  // Selected genre
$sort   = $_GET['sort'] ?? 'rating';                   // Sort mode ('rating', 'year', 'seasons', or 'title')

// Fetch unique genres present in the series table
$genreList = rows($db->query('SELECT DISTINCT genre FROM series ORDER BY genre ASC'));

// Build dynamic WHERE clause safely using prepared statements
$where  = array();
$types  = '';
$params = array();

if ($search !== '') {
    $where[]  = '(s.title LIKE ? OR s.creator LIKE ? OR s.cast_main LIKE ?)'; // Searches creator instead of director
    $like     = '%' . $search . '%';
    $types   .= 'sss';
    $params[] = $like;
    $params[] = $like;
    $params[] = $like;
}

if ($genre !== '') {
    $where[]  = 's.genre = ?';
    $types   .= 's';
    $params[] = $genre;
}

$sql = series_select_sql();                            // Base SELECT + LEFT JOIN series_ratings
if (!empty($where)) {
    $sql .= ' WHERE ' . implode(' AND ', $where);
}
$sql .= ' GROUP BY s.id';                              // Aggregate user ratings per series

// Whitelisted ORDER BY clauses (includes extra "seasons" sort option specific to TV series)
if ($sort === 'year') {
    $sql .= ' ORDER BY s.release_year DESC, s.title ASC';
} elseif ($sort === 'title') {
    $sql .= ' ORDER BY s.title ASC';
} elseif ($sort === 'seasons') {
    $sql .= ' ORDER BY s.seasons DESC, s.episodes DESC, s.title ASC'; // Sort by most seasons, then episodes
} else {
    $sql .= ' ORDER BY shown DESC, s.imdb_rating DESC'; // Default: highest rating first
}

$stmt = $db->prepare($sql);
if (!empty($params)) {
    $stmt->bind_param($types, ...$params);
}
$stmt->execute();
$seriesList = rows($stmt->get_result());
$stmt->close();

include 'includes/header.php';
?>
<link rel="stylesheet" href="css/movies.css">          <!-- Reuses movies.css grid & filter styling -->

<main class="movies-page">
  <section class="catalog-header">
    <h1>All Series (<?= count($seriesList) ?>)</h1>    <!-- Total matched series count -->

    <form method="get" action="series.php" class="filter-bar">
      <input
        type="text"
        id="movie-search"
        name="q"
        placeholder="Search series, creator, or cast..."
        value="<?= e($search) ?>"
      >

      <select id="genre-filter" name="genre">
        <option value="">All Genres</option>
        <?php foreach ($genreList as $g): ?>
          <option value="<?= e($g['genre']) ?>" <?= $genre === $g['genre'] ? 'selected' : '' ?>>
            <?= e($g['genre']) ?>
          </option>
        <?php endforeach; ?>
      </select>

      <select id="sort-filter" name="sort">
        <option value="rating" <?= $sort === 'rating' ? 'selected' : '' ?>>Highest Rated</option>
        <option value="year" <?= $sort === 'year' ? 'selected' : '' ?>>Newest First</option>
        <option value="seasons" <?= $sort === 'seasons' ? 'selected' : '' ?>>Most Seasons</option>
        <option value="title" <?= $sort === 'title' ? 'selected' : '' ?>>Title (A–Z)</option>
      </select>

      <button type="submit">Apply</button>
      <?php if ($search !== '' || $genre !== ''): ?>
        <a href="series.php" class="btn-reset">Reset</a>
      <?php endif; ?>
    </form>
  </section>

  <section id="movies-grid" class="movies-grid">
    <?php if (empty($seriesList)): ?>
      <p class="empty-message">No series matched your filter criteria.</p>
    <?php else: ?>
      <?php foreach ($seriesList as $s): ?>
        <?= series_card($s) ?>                         <!-- Render each TV series card -->
      <?php endforeach; ?>
    <?php endif; ?>
  </section>
</main>

<script src="js/movies.js"></script>                   <!-- Reuses card reveal & instant filter JS -->
<?php include 'includes/footer.php'; ?>