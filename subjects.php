<?php
require __DIR__ . '/../../includes/bootstrap.php';
require ROOT . '/controllers/SubjectController.php';
require_role('admin');
SubjectController::handle();
$subjects = rows('SELECT s.*, (SELECT COUNT(*) FROM exams e WHERE e.subject_id = s.id) n FROM subjects s ORDER BY name');
$pageTitle = 'Subjects';
include ROOT . '/includes/header.php';
?>
<h1>Subjects</h1>
<section class="card">
  <form method="post" class="inline-form">
    <?= csrf_field() ?><input type="hidden" name="action" value="create">
    <input name="name" placeholder="Subject name" required>
    <input name="description" placeholder="Description (optional)">
    <button class="btn">Add subject</button>
  </form>
</section>
<section class="card"><table class="table">
  <thead><tr><th>Name</th><th>Description</th><th>Exams</th><th></th></tr></thead><tbody>
  <?php foreach ($subjects as $s): ?>
    <tr><td><?= e($s['name']) ?></td><td><?= e($s['description']) ?></td><td><?= (int)$s['n'] ?></td>
      <td class="actions"><form method="post" data-confirm="Delete this subject?"><?= csrf_field() ?>
        <input type="hidden" name="id" value="<?= (int)$s['id'] ?>">
        <button class="btn btn-sm btn-danger" name="action" value="delete">Delete</button></form></td></tr>
  <?php endforeach; ?></tbody></table></section>
<?php include ROOT . '/includes/footer.php'; ?>
