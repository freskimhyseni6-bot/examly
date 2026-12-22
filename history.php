<?php
require __DIR__ . '/../../includes/bootstrap.php';
$u = require_role('student');
$hist = rows("SELECT a.*, e.title, e.pass_mark FROM exam_attempts a JOIN exams e ON e.id = a.exam_id
              WHERE a.student_id = ? AND a.status <> 'in_progress' ORDER BY a.submitted_at DESC", [$u['id']]);
$pageTitle = 'My results';
include ROOT . '/includes/header.php';
?>
<h1>My results</h1>
<section class="card"><table class="table"><thead><tr><th>Exam</th><th>Score</th><th>%</th><th>Result</th><th>Submitted</th><th></th></tr></thead><tbody>
<?php foreach ($hist as $h): $ok = $h['percentage'] >= $h['pass_mark']; ?>
  <tr><td><?= e($h['title']) ?></td><td><?= e($h['score']) ?>/<?= e($h['total_marks']) ?></td><td><?= e($h['percentage']) ?></td>
    <td><span class="badge <?= $ok ? 'b-ok' : 'b-bad' ?>"><?= $ok ? 'Passed' : 'Failed' ?></span></td><td><?= e($h['submitted_at']) ?></td>
    <td><a class="btn btn-sm btn-light" href="<?= url('pages/student/result.php?attempt=' . $h['id']) ?>">Review</a></td></tr>
<?php endforeach; if (!$hist): ?><tr><td colspan="6" class="muted">You have not taken any exams yet.</td></tr><?php endif; ?>
</tbody></table></section>
<?php include ROOT . '/includes/footer.php'; ?>
