<?php
include 'utilities.php';                               // Load DB, session, and helper functions

// Read GET filter parameters with safe defaults
$search = trim($_GET['q'] ?? '');                      // Search text (title, director, or cast)
$genre  = trim($_GET['genre'] ?? '');                  // Selected genre filter
$sort   = $_GET['sort'] ?? 'rating';                   // Sort order ('rating', 'year', or 'title')

// Populate genre dropdown dynamically from distinct genres in the database
$genreList = rows($db->query('SELECT DISTINCT genre FROM movies ORDER BY genre ASC'));

// Build dynamic WHERE clause using prepared statement placeholders to prevent SQL injection
$where  = array();                                     // List of SQL conditions
$types  = '';                                          // mysqli bind_param type string (e.g., 'ss')
$params = array();                                     // Bound parameter values

if ($search !== '') {                                  // If user typed a search keyword
    $where[]  = '(m.title LIKE ? OR m.director LIKE ? OR m.cast_main LIKE ?)'; // Match across 3 columns
    $like     = '%' . $search . '%';                   // Wrap keyword with SQL wildcards for partial matching
    $types   .= 'sss';                                 // Append 3 string parameter types
    $params[] = $like;                                 // Bind to m.title
    $params[] = $like;                                 // Bind to m.director
    $params[] = $like;                                 // Bind to m.cast_main
}

if ($genre !== '') {                                   // If user selected a specific genre
    $where[]  = 'm.genre = ?';                         // Exact match on genre column
    $types   .= 's';                                   // Append 1 string parameter type
    $params[] = $genre;                                // Bind genre value
}

$sql = movie_select_sql();                             // Start with base SELECT + LEFT JOIN ratings
if (!empty($where)) {                                  // Attach WHERE clause only if filters are active
    $sql .= ' WHERE ' . implode(' AND ', $where);
}
$sql .= ' GROUP BY m.id';                              // Group rows per movie so AVG() and COUNT() work properly

// Whitelist sort options (never inject raw $_GET['sort'] directly into SQL)
if ($sort === 'year') {
    $sql .= ' ORDER BY m.release_year DESC, m.title ASC';
} elseif ($sort === 'title') {
    $sql .= ' ORDER BY m.title ASC';
} else {
    $sql .= ' ORDER BY shown DESC, m.imdb_rating DESC'; // Default: highest effective rating first
}

$stmt = $db->prepare($sql);                            // Prepare parameterized SQL statement
if (!empty($params)) {                                 // Bind parameters only when filters were added
    $stmt->bind_param($types, ...$params);             // Argument unpacking (...) passes array items as bind arguments
}
$stmt->execute();                                      // Execute query
$movies = rows($stmt->get_result());                   // Fetch all matching movie rows
$stmt->close();                                        // Free statement resources

include 'includes/header.php';
?>
<link rel="stylesheet" href="css/movies.css">

<main class="movies-page">
  <section class="catalog-header">
    <h1>All Movies (<?= count($movies) ?>)</h1>        <!-- Display count of currently matched movies -->

    <form method="get" action="movies.php" class="filter-bar"> <!-- GET form keeps filter state in URL -->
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
      <?php if ($search !== '' || $genre !== ''): ?>   <!-- Show Reset pill only when a filter is active -->
        <a href="movies.php" class="btn-reset">Reset</a>
      <?php endif; ?>
    </form>
  </section>

  <section id="movies-grid" class="movies-grid">
    <?php if (empty($movies)): ?>
      <p class="empty-message">No movies matched your filter criteria.</p>
    <?php else: ?>
      <?php foreach ($movies as $m): ?>
        <?= card($m) ?>                                <!-- Render each movie card -->
      <?php endforeach; ?>
    <?php endif; ?>
  </section>
</main>

<script src="js/movies.js"></script>
<?php include 'includes/footer.php'; ?>