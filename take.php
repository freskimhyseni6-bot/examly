<?php
require __DIR__ . '/../../includes/bootstrap.php';
require ROOT . '/controllers/AttemptController.php';
$u = require_role('student');
$id = (int)($_GET['attempt'] ?? $_POST['attempt'] ?? 0);
if (is_post()) { csrf_check(); AttemptController::submit($u, $id); }

$att = row("SELECT a.*, e.title, e.duration_minutes,
    TIMESTAMPDIFF(SECOND, NOW(), DATE_ADD(a.started_at, INTERVAL e.duration_minutes MINUTE)) AS remaining
    FROM exam_attempts a JOIN exams e ON e.id = a.exam_id WHERE a.id = ? AND a.student_id = ?", [$id, $u['id']]);
if (!$att) redirect('pages/student/exams.php');
if ($att['status'] !== 'in_progress') redirect("pages/student/result.php?attempt=$id");
if ((int)$att['remaining'] <= 0) AttemptController::submit($u, $id, true);

$qs = rows('SELECT id, question_text, option_a, option_b, option_c, option_d, marks FROM questions WHERE exam_id = ? ORDER BY id', [$att['exam_id']]);
$pageTitle = $att['title']; $examJs = true;
include ROOT . '/includes/header.php';
?>
<div class="exam-bar">
  <div><h1><?= e($att['title']) ?></h1><small class="muted"><span id="answered">0</span> / <?= count($qs) ?> answered</small></div>
  <div class="timer" id="timer" data-remaining="<?= (int)$att['remaining'] ?>">--:--</div>
</div>
<form method="post" id="examForm">
  <?= csrf_field() ?><input type="hidden" name="attempt" value="<?= $id ?>">
  <?php foreach ($qs as $i => $q): ?>
    <section class="card q-card">
      <p class="q-text"><strong><?= $i + 1 ?>.</strong> <?= e($q['question_text']) ?> <small class="muted">(<?= (int)$q['marks'] ?> mk)</small></p>
      <?php foreach (['A', 'B', 'C', 'D'] as $L): ?>
        <label class="choice"><input type="radio" name="q[<?= (int)$q['id'] ?>]" value="<?= $L ?>"> <b><?= $L ?>.</b> <?= e($q['option_' . strtolower($L)]) ?></label>
      <?php endforeach; ?>
    </section>
  <?php endforeach; ?>
  <button class="btn btn-lg" data-confirm-btn="Submit your exam now?">Submit exam</button>
</form>
<?php include ROOT . '/includes/footer.php'; ?>
