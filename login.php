<?php
require __DIR__ . '/../includes/bootstrap.php';
require ROOT . '/controllers/AuthController.php';
if ($u = current_user()) redirect(home_for($u['role']));
$error = is_post() ? AuthController::login() : null;
$pageTitle = 'Sign in';
include ROOT . '/includes/header.php';
?>
<div class="auth-card">
  <h1 class="logo">Exam<span>ly</span></h1>
  <h2>Sign in</h2>
  <?php if ($error): ?><div class="alert alert-error"><?= e($error) ?></div><?php endif; ?>
  <form method="post" autocomplete="on">
    <?= csrf_field() ?>
    <label>Email <input type="email" name="email" value="<?= e($_POST['email'] ?? '') ?>" required autofocus></label>
    <label>Password <input type="password" name="password" required></label>
    <button class="btn block">Sign in</button>
  </form>
  <p class="muted center">New student? <a href="<?= url('pages/register.php') ?>">Create an account</a></p>
  <details class="demo"><summary>Demo accounts</summary>
    <table class="table small">
      <tr><td>Admin</td><td>admin@examly.test</td><td>Admin@123</td></tr>
      <tr><td>Teacher</td><td>teacher1@examly.test</td><td>Teacher@123</td></tr>
      <tr><td>Teacher</td><td>teacher2@examly.test</td><td>Teacher@123</td></tr>
      <tr><td>Student</td><td>student1@examly.test</td><td>Student@123</td></tr>
      <tr><td>Student</td><td>student5@examly.test</td><td>Student@123</td></tr>
    </table>
  </details>
</div>
<?php include ROOT . '/includes/footer.php'; ?>
