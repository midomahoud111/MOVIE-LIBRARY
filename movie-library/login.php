<?php
include 'utilities.php'; //زى ما قلت فى الملف بتاعها دى الى بتستدعى الداتابيز

// لو اليوزر مسجل مش محتاج تظهرلة قايمة التسجيل
if (logged_in()) {
    header('Location: index.php');
    exit;
}

$error = '';
$email = '';

if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['login'])) {
    $email    = trim($_POST['email'] ?? '');
    $password = $_POST['password'] ?? '';

    if ($email === '' || $password === '') { //بتتاكد ان الخانات مش فاضية 
        $error = 'Please enter your email and password.';
    } else {
        // The email comes from the user بتبحث عن اليوزر فى الداتا بيز
        $stmt = $db->prepare('SELECT id, username, password_hash FROM users WHERE email = ?');
        $stmt->bind_param('s', $email);
        $stmt->execute();
        $user = $stmt->get_result()->fetch_assoc();
        $stmt->close();

        // Same message for "no such email" and "wrong password" on purpose بتتحقق من الباسوورد
        if ($user && password_verify($password, $user['password_hash'])) {
            session_regenerate_id(true);
            $_SESSION['user_id']  = (int)$user['id'];
            $_SESSION['username'] = $user['username'];
            header('Location: index.php');
            exit;
        }
        $error = 'Wrong email or password.';
    }
}

include 'includes/header.php';
?>
<link rel="stylesheet" href="css/login.css">
<!-- بيحمل ملف ال css بتاع الصفحة -->

<main class="login-page">
  <section class="login-box">
    <h1>Log in</h1>

    <?php if ($error !== ''): ?>
      <div class="form-error"><?= e($error) ?></div>
    <?php endif; ?>


    <div id="js-error" class="form-error" hidden></div>

    <form method="post" action="login.php">
      <label for="email">Email</label>
      <input type="email" id="email" name="email" value="<?= e($email) ?>" required>

      <label for="password">Password</label>
      <input type="password" id="password" name="password" required>

      <button type="submit" name="login">Log in</button>
    </form>

    <p class="login-switch">No account yet? <a href="register.php">Create one</a></p>
  </section>
</main>

<script src="js/login.js"></script>
<?php include 'includes/footer.php'; ?>
