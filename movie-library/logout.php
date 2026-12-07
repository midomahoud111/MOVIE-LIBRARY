<?php
include 'utilities.php';

//1.Empty everything stored
$_SESSION = array();
// 2. Delete the session cookie from the browser
if (ini_get('session.use_cookies')) {
    $p = session_get_cookie_params();
    setcookie(session_name(), '', time() - 42000,
              $p['path'], $p['domain'], $p['secure'], $p['httponly']);
}

//3.Destroy the session 
session_destroy();

//4.back to the home page
header('Location: index.php');
exit;
