<?php
require __DIR__ . '/../includes/bootstrap.php';
require ROOT . '/controllers/AuthController.php';
if ($u = current_user()) redirect(home_for($u['role']));
$error = is_post() ? AuthController::register() : null;
$pageTitle = 'Create account';
include ROOT . '/includes/header.php';
?>
<div class="auth-card">
  <h1 class="logo">Exam<span>ly</span></h1>
  <h2>Student sign-up</h2>
  <?php if ($error): ?><div class="alert alert-error"><?= e($error) ?></div><?php endif; ?>
  <form method="post">
    <?= csrf_field() ?>
    <label>Full name <input name="name" value="<?= e($_POST['name'] ?? '') ?>" required></label>
    <label>Email <input type="email" name="email" value="<?= e($_POST['email'] ?? '') ?>" required></label>
    <label>Password (min 8 characters) <input type="password" name="password" minlength="8" required></label>
    <button class="btn block">Create account</button>
  </form>
  <p class="muted center">Already registered? <a href="<?= url('pages/login.php') ?>">Sign in</a></p>
</div>
<?php include ROOT . '/includes/footer.php'; ?>
