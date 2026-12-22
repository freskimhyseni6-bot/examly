<?php
require __DIR__ . '/../../includes/bootstrap.php';
require ROOT . '/controllers/UserController.php';
$u = require_role('admin');
UserController::handle($u);
$users = rows("SELECT * FROM users ORDER BY FIELD(role, 'admin','teacher','student'), name");
$pageTitle = 'Users';
include ROOT . '/includes/header.php';
?>
<h1>Users</h1>
<section class="card">
  <h3>Add user</h3>
  <form method="post" class="inline-form">
    <?= csrf_field() ?><input type="hidden" name="action" value="create">
    <input name="name" placeholder="Full name" required>
    <input type="email" name="email" placeholder="Email" required>
    <input type="password" name="password" placeholder="Password (8+)" minlength="8" required>
    <select name="role"><option value="student">Student</option><option value="teacher">Teacher</option><option value="admin">Admin</option></select>
    <button class="btn">Create</button>
  </form>
</section>
<section class="card">
  <div class="table-wrap"><table class="table">
    <thead><tr><th>Name</th><th>Email</th><th>Role</th><th>Status</th><th>Joined</th><th></th></tr></thead>
    <tbody>
    <?php foreach ($users as $r): ?>
      <tr>
        <td><?= e($r['name']) ?></td><td><?= e($r['email']) ?></td>
        <td><span class="badge b-<?= e($r['role']) ?>"><?= e($r['role']) ?></span></td>
        <td><span class="badge <?= $r['status'] === 'active' ? 'b-ok' : 'b-bad' ?>"><?= e($r['status']) ?></span></td>
        <td><?= e(substr($r['created_at'], 0, 10)) ?></td>
        <td class="actions">
          <?php if ((int)$r['id'] !== $u['id']): ?>
            <form method="post"><?= csrf_field() ?><input type="hidden" name="id" value="<?= (int)$r['id'] ?>">
              <button class="btn btn-sm btn-light" name="action" value="toggle"><?= $r['status'] === 'active' ? 'Disable' : 'Enable' ?></button></form>
            <form method="post" data-confirm="Delete this user and all their data?"><?= csrf_field() ?><input type="hidden" name="id" value="<?= (int)$r['id'] ?>">
              <button class="btn btn-sm btn-danger" name="action" value="delete">Delete</button></form>
          <?php else: ?><small class="muted">you</small><?php endif; ?>
        </td>
      </tr>
    <?php endforeach; ?>
    </tbody></table></div>
</section>
<?php include ROOT . '/includes/footer.php'; ?>
