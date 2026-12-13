<?php
include 'utilities.php';
//if the user already looged in dont show this page
if (logged_in()) {
    header('Location: index.php');
    exit;
}
$errors   = array();
$username = '';
$email    = '';
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['register'])) {
    $username = trim($_POST['username'] ?? '');
    $email    = trim($_POST['email'] ?? '');
    $password = $_POST['password'] ?? '';
    $confirm  = $_POST['confirm'] ?? '';
    //Check the data
    if (!preg_match('/^[\p{L}\p{N}_]{3,50}$/u', $username)) {
        $errors[] = 'Username must be 3 to 50 characters: letters, numbers or underscore only.';
    }
    if (!filter_var($email, FILTER_VALIDATE_EMAIL) || strlen($email) > 100) {
        $errors[] = 'Please enter a valid email address.';
    }
    if (strlen($password) < 8 || strlen($password) > 72) {
        $errors[] = 'Password must be between 8 and 72 characters.';
    }
    if ($password !== $confirm) {
        $errors[] = 'The two passwords do not match.';
    }
    //Check that username amd email are not taken
    if (empty($errors)) {
        $stmt = $db->prepare('SELECT id FROM users WHERE username = ?');
        $stmt->bind_param('s', $username);
        $stmt->execute();
        if ($stmt->get_result()->fetch_assoc()) {
            $errors[] = 'This username is already taken.';
        }
        $stmt->close();
        $stmt = $db->prepare('SELECT id FROM users WHERE email = ?');
        $stmt->bind_param('s', $email);
        $stmt->execute();
        if ($stmt->get_result()->fetch_assoc()) {
            $errors[] = 'This email is already registered.';
        }
        $stmt->close();
    }
    //Saves the new account
    if (empty($errors)) {
        $hash = password_hash($password, PASSWORD_DEFAULT);
        $stmt = $db->prepare('INSERT INTO users (username, email, password_hash) VALUES (?, ?, ?)');
        $stmt->bind_param('sss', $username, $email, $hash);
        if ($stmt->execute()) {
            //Log the new user in and send him to the home page
            session_regenerate_id(true);
            $_SESSION['user_id']  = (int)$db->insert_id;
            $_SESSION['username'] = $username;
            $stmt->close();
            header('Location: index.php');
            exit;
        }
        //1062 = duplicate value
        if ($db->errno === 1062) {
            $errors[] = 'This username or email is already registered.';
        } else {
            $errors[] = 'Something went wrong. Please try again.';
        }
        $stmt->close();
    }
}
include 'includes/header.php';
?>
<link rel="stylesheet" href="css/register.css">
<main class="register-page">
  <section class="register-box">
    <h1>Create account</h1>
    
    <?php if (!empty($errors)): ?>
      <ul class="form-error">
        <?php foreach ($errors as $err): ?>
          <li><?= e($err) ?></li>
        <?php endforeach; ?>
      </ul>
    <?php endif; ?>
    <!-- filled by js/register.js when the browser side check fails -->
    <div id="js-error" class="form-error" hidden></div>

    <form method="post" action="register.php">
      <label for="username">Username</label>
      <input type="text" id="username" name="username" value="<?= e($username) ?>" required>

      <label for="email">Email</label>
      <input type="email" id="email" name="email" value="<?= e($email) ?>" required>

      <label for="password">Password</label>
      <input type="password" id="password" name="password" autocomplete="new-password" required>
      <!-- password strength shown by js/register.js -->
      <div id="strength"></div>

      <label for="confirm">Confirm password</label>
      <input type="password" id="confirm" name="confirm" autocomplete="new-password" required>

      <button type="submit" name="register">Create account</button>
    </form>

    <p class="register-switch">Already have an account? <a href="login.php">Log in</a></p>
  </section>
</main>

<script src="js/register.js"></script>
<?php include 'includes/footer.php'; ?>
