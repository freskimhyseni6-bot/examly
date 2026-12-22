<?php
$user = current_user();
$menus = [
    'admin'   => [['dashboard', 'Dashboard'], ['users', 'Users'], ['subjects', 'Subjects'], ['exams', 'All exams']],
    'teacher' => [['dashboard', 'Dashboard'], ['exams', 'My exams'], ['exam_form', 'New exam']],
    'student' => [['dashboard', 'Dashboard'], ['exams', 'Available exams'], ['history', 'My results']],
];
$current = basename($_SERVER['SCRIPT_NAME'], '.php');
?><!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title><?= e(($pageTitle ?? '') . ' · ' . APP_NAME) ?></title>
<link rel="stylesheet" href="<?= url('assets/css/style.css') ?>">
</head>
<body class="<?= $user ? 'app' : 'guest' ?>">
<?php if ($user): ?>
<aside class="sidebar">
  <a class="brand" href="<?= url(home_for($user['role'])) ?>">Exam<span>ly</span></a>
  <nav>
    <?php foreach ($menus[$user['role']] as [$slug, $label]): ?>
      <a class="<?= $current === $slug ? 'active' : '' ?>" href="<?= url("pages/{$user['role']}/$slug.php") ?>"><?= e($label) ?></a>
    <?php endforeach; ?>
  </nav>
  <div class="me">
    <strong><?= e($user['name']) ?></strong>
    <small><?= e(ucfirst($user['role'])) ?></small>
    <a href="<?= url('pages/logout.php') ?>">Sign out</a>
  </div>
</aside>
<main class="content">
<?php else: ?>
<main class="auth">
<?php endif; ?>
<?php if ($f = flash()): ?>
  <div class="alert alert-<?= e($f[1]) ?>"><?= e($f[0]) ?></div>
<?php endif; ?>
