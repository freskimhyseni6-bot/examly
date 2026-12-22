<?php
require __DIR__ . '/includes/bootstrap.php';
if ($u = current_user()) redirect(home_for($u['role']));
$pageTitle = 'Welcome';
include ROOT . '/includes/header.php';
?>
<div class="auth-card hero">
  <h1 class="logo">Exam<span>ly</span></h1>
  <p class="muted">Create, take and analyse online exams — for admins, teachers and students.</p>
  <div class="row center">
    <a class="btn" href="<?= url('pages/login.php') ?>">Sign in</a>
    <a class="btn btn-light" href="<?= url('pages/register.php') ?>">Student sign-up</a>
  </div>
</div>
<?php include ROOT . '/includes/footer.php'; ?>
