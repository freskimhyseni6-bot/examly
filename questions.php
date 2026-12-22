<?php
require __DIR__ . '/../../includes/bootstrap.php';
require ROOT . '/controllers/ExamController.php';
$u = require_role('teacher');
$examId = (int)($_GET['exam'] ?? 0);
$exam = ExamController::owned($examId, $u);
if (!$exam) redirect('pages/teacher/exams.php');
$error = is_post() ? ExamController::question($u, $examId) : null;
$qs = rows('SELECT * FROM questions WHERE exam_id = ? ORDER BY id', [$examId]);
$pageTitle = 'Questions';
include ROOT . '/includes/header.php';
?>
<div class="row between"><h1>Questions — <?= e($exam['title']) ?></h1><a class="btn btn-light" href="<?= url('pages/teacher/exams.php') ?>">← Back to exams</a></div>
<div class="grid-2 wide-left">
<section class="card"><h3><?= count($qs) ?> question(s)</h3>
  <?php foreach ($qs as $i => $q): ?>
    <div class="q-item">
      <div class="row between"><strong><?= $i + 1 ?>. <?= e($q['question_text']) ?> <small class="muted">(<?= (int)$q['marks'] ?> mk)</small></strong>
        <form method="post" data-confirm="Delete this question?"><?= csrf_field() ?><input type="hidden" name="id" value="<?= (int)$q['id'] ?>">
          <button class="btn btn-sm btn-danger" name="action" value="delete">Delete</button></form></div>
      <ul class="opts"><?php foreach (['A', 'B', 'C', 'D'] as $L): ?>
        <li class="<?= $q['correct_option'] === $L ? 'right' : '' ?>"><b><?= $L ?>.</b> <?= e($q['option_' . strtolower($L)]) ?></li><?php endforeach; ?></ul>
    </div>
  <?php endforeach; if (!$qs): ?><p class="muted">No questions yet. Add one using the form.</p><?php endif; ?>
</section>
<section class="card"><h3>Add question</h3>
  <?php if ($error): ?><div class="alert alert-error"><?= e($error) ?></div><?php endif; ?>
  <form method="post">
    <?= csrf_field() ?><input type="hidden" name="action" value="add">
    <label>Question <textarea name="question_text" rows="3" required><?= e($_POST['question_text'] ?? '') ?></textarea></label>
    <?php foreach (['a', 'b', 'c', 'd'] as $L): ?>
      <label>Option <?= strtoupper($L) ?> <input name="option_<?= $L ?>" value="<?= e($_POST['option_' . $L] ?? '') ?>" required></label>
    <?php endforeach; ?>
    <div class="row">
      <label>Correct answer <select name="correct_option" required><option value="">Choose…</option><?php foreach (['A', 'B', 'C', 'D'] as $L): ?><option><?= $L ?></option><?php endforeach; ?></select></label>
      <label>Marks <input type="number" name="marks" min="1" max="100" value="1" required></label>
    </div>
    <button class="btn">Add question</button>
  </form>
</section>
</div>
<?php include ROOT . '/includes/footer.php'; ?>
