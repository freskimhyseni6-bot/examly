<?php
require __DIR__ . '/../../includes/bootstrap.php';
require ROOT . '/controllers/ExamController.php';
$u = require_role('teacher');
$id = (int)($_GET['id'] ?? $_POST['id'] ?? 0);
$exam = $id ? ExamController::owned($id, $u) : null;
if ($id && !$exam) redirect('pages/teacher/exams.php');
$error = is_post() ? ExamController::save($u) : null;
$subjects = rows('SELECT id, name FROM subjects ORDER BY name');
$v = $exam ?: ['title' => '', 'description' => '', 'subject_id' => 0, 'duration_minutes' => 30, 'pass_mark' => 50];
if (is_post()) $v = array_merge($v, array_intersect_key($_POST, $v));
$pageTitle = $id ? 'Edit exam' : 'New exam';
include ROOT . '/includes/header.php';
?>
<h1><?= e($pageTitle) ?></h1>
<section class="card narrow">
  <?php if ($error): ?><div class="alert alert-error"><?= e($error) ?></div><?php endif; ?>
  <form method="post">
    <?= csrf_field() ?><input type="hidden" name="id" value="<?= $id ?>">
    <label>Title <input name="title" value="<?= e($v['title']) ?>" required></label>
    <label>Description <textarea name="description" rows="3"><?= e($v['description']) ?></textarea></label>
    <label>Subject <select name="subject_id" required><option value="">Choose…</option>
      <?php foreach ($subjects as $s): ?><option value="<?= (int)$s['id'] ?>" <?= (int)$v['subject_id'] === (int)$s['id'] ? 'selected' : '' ?>><?= e($s['name']) ?></option><?php endforeach; ?>
    </select></label>
    <div class="row">
      <label>Duration (minutes) <input type="number" name="duration_minutes" min="1" max="300" value="<?= (int)$v['duration_minutes'] ?>" required></label>
      <label>Pass mark (%) <input type="number" name="pass_mark" min="0" max="100" value="<?= (int)$v['pass_mark'] ?>" required></label>
    </div>
    <button class="btn">Save &amp; continue</button>
  </form>
</section>
<?php include ROOT . '/includes/footer.php'; ?>
