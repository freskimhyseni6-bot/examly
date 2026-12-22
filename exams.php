<?php
require __DIR__ . '/../../includes/bootstrap.php';
require ROOT . '/controllers/ExamController.php';
$u = require_role('teacher');
if (is_post()) ExamController::action($u);
$exams = rows("SELECT e.*, s.name subject,
    (SELECT COUNT(*) FROM questions q WHERE q.exam_id = e.id) qn,
    (SELECT COUNT(*) FROM exam_attempts a WHERE a.exam_id = e.id AND a.status <> 'in_progress') an
    FROM exams e JOIN subjects s ON s.id = e.subject_id WHERE e.teacher_id = ? ORDER BY e.id DESC", [$u['id']]);
$pageTitle = 'My exams';
include ROOT . '/includes/header.php';
?>
<div class="row between"><h1>My exams</h1><a class="btn" href="<?= url('pages/teacher/exam_form.php') ?>">+ New exam</a></div>
<section class="card"><div class="table-wrap"><table class="table">
  <thead><tr><th>Title</th><th>Subject</th><th>Time</th><th>Pass</th><th>Questions</th><th>Results</th><th>Status</th><th></th></tr></thead><tbody>
  <?php foreach ($exams as $x): ?>
    <tr><td><?= e($x['title']) ?></td><td><?= e($x['subject']) ?></td><td><?= (int)$x['duration_minutes'] ?> min</td><td><?= (int)$x['pass_mark'] ?>%</td>
      <td><a href="<?= url('pages/teacher/questions.php?exam=' . $x['id']) ?>"><?= (int)$x['qn'] ?> · manage</a></td>
      <td><a href="<?= url('pages/teacher/results.php?exam=' . $x['id']) ?>"><?= (int)$x['an'] ?> · view</a></td>
      <td><span class="badge <?= $x['status'] === 'published' ? 'b-ok' : 'b-warn' ?>"><?= e($x['status']) ?></span></td>
      <td class="actions">
        <a class="btn btn-sm btn-light" href="<?= url('pages/teacher/exam_form.php?id=' . $x['id']) ?>">Edit</a>
        <form method="post"><?= csrf_field() ?><input type="hidden" name="id" value="<?= (int)$x['id'] ?>">
          <button class="btn btn-sm btn-light" name="action" value="toggle"><?= $x['status'] === 'published' ? 'Unpublish' : 'Publish' ?></button></form>
        <form method="post" data-confirm="Delete this exam and all its results?"><?= csrf_field() ?><input type="hidden" name="id" value="<?= (int)$x['id'] ?>">
          <button class="btn btn-sm btn-danger" name="action" value="delete">Delete</button></form>
      </td></tr>
  <?php endforeach; if (!$exams): ?><tr><td colspan="8" class="muted">No exams yet — create your first one.</td></tr><?php endif; ?>
  </tbody></table></div></section>
<?php include ROOT . '/includes/footer.php'; ?>
