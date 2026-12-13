<?php
include 'utilities.php';

$search = trim($_GET['q'] ?? '');
$genre  = trim($_GET['genre'] ?? '');
$sort   = $_GET['sort'] ?? 'rating';

// Fetch distinct genres for filter dropdown
$genreList = rows($db->query('SELECT DISTINCT genre FROM movies ORDER BY genre ASC'));

// Build dynamic WHERE clause safely
$where  = array();
$types  = '';
$params = array();

if ($search !== '') {
    $where[]  = '(m.title LIKE ? OR m.director LIKE ? OR m.cast_main LIKE ?)';
    $like     = '%' . $search . '%';
    $types   .= 'sss';
    $params[] = $like;
    $params[] = $like;
    $params[] = $like;
}

if ($genre !== '') {
    $where[]  = 'm.genre = ?';
    $types   .= 's';
    $params[] = $genre;
}

$sql = movie_select_sql();
if (!empty($where)) {
    $sql .= ' WHERE ' . implode(' AND ', $where);
}
$sql .= ' GROUP BY m.id';

if ($sort === 'year') {
    $sql .= ' ORDER BY m.release_year DESC, m.title ASC';
} elseif ($sort === 'title') {
    $sql .= ' ORDER BY m.title ASC';
} else {
    $sql .= ' ORDER BY shown DESC, m.imdb_rating DESC';
}

$stmt = $db->prepare($sql);
if (!empty($params)) {
    $stmt->bind_param($types, ...$params);
}
$stmt->execute();
$movies = rows($stmt->get_result());
$stmt->close();

include 'includes/header.php';
?>
<link rel="stylesheet" href="css/movies.css">

<main class="movies-page">
  <section class="catalog-header">
    <h1>All Movies (<?= count($movies) ?>)</h1>

    <form method="get" action="movies.php" class="filter-bar">
      <input
        type="text"
        id="movie-search"
        name="q"
        placeholder="Search title, director, or cast..."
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
        <option value="title" <?= $sort === 'title' ? 'selected' : '' ?>>Title (A–Z)</option>
      </select>

      <button type="submit">Apply</button>
      <?php if ($search !== '' || $genre !== ''): ?>
        <a href="movies.php" class="btn-reset">Reset</a>
      <?php endif; ?>
    </form>
  </section>

  <section id="movies-grid" class="movies-grid">
    <?php if (empty($movies)): ?>
      <p class="empty-message">No movies matched your filter criteria.</p>
    <?php else: ?>
      <?php foreach ($movies as $m): ?>
        <?= card($m) ?>
      <?php endforeach; ?>
    <?php endif; ?>
  </section>
</main>

<script src="js/movies.js"></script>
<?php include 'includes/footer.php'; ?>
