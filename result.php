<?php
require __DIR__ . '/../../includes/bootstrap.php';
$u = require_role('student');
$id = (int)($_GET['attempt'] ?? 0);
$att = row("SELECT a.*, e.title, e.pass_mark FROM exam_attempts a JOIN exams e ON e.id = a.exam_id
            WHERE a.id = ? AND a.student_id = ? AND a.status <> 'in_progress'", [$id, $u['id']]);
if (!$att) redirect('pages/student/history.php');
$rev = rows('SELECT q.*, an.selected_option, an.is_correct FROM questions q
             LEFT JOIN answers an ON an.question_id = q.id AND an.attempt_id = ? WHERE q.exam_id = ? ORDER BY q.id', [$id, $att['exam_id']]);
$ok = $att['percentage'] >= $att['pass_mark'];
$pageTitle = 'Result';
include ROOT . '/includes/header.php';
?>
<div class="row between"><h1><?= e($att['title']) ?></h1><a class="btn btn-light" href="<?= url('pages/student/history.php') ?>">← My results</a></div>
<section class="card result-hero <?= $ok ? 'pass' : 'fail' ?>">
  <div class="big"><?= e($att['percentage']) ?>%</div>
  <div><strong><?= $ok ? 'Passed' : 'Not passed' ?></strong> — <?= e($att['score']) ?> of <?= e($att['total_marks']) ?> marks (pass mark <?= (int)$att['pass_mark'] ?>%)
    <?= $att['status'] === 'expired' ? '<br><small>The time limit was exceeded.</small>' : '' ?></div>
</section>
<h3>Answer review</h3>
<?php foreach ($rev as $i => $q): ?>
  <section class="card q-card">
    <p class="q-text"><strong><?= $i + 1 ?>.</strong> <?= e($q['question_text']) ?></p>
    <?php foreach (['A', 'B', 'C', 'D'] as $L):
      $cls = $L === $q['correct_option'] ? 'right' : ($L === $q['selected_option'] ? 'wrong' : ''); ?>
      <div class="choice <?= $cls ?>"><b><?= $L ?>.</b> <?= e($q['option_' . strtolower($L)]) ?>
        <?= $L === $q['selected_option'] ? '<em>(your answer)</em>' : '' ?></div>
    <?php endforeach; if ($q['selected_option'] === null): ?><small class="muted">Not answered.</small><?php endif; ?>
  </section>
<?php endforeach; ?>
<?php include ROOT . '/includes/footer.php'; ?>
