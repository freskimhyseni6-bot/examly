<?php
require __DIR__ . '/../../includes/bootstrap.php';
require ROOT . '/controllers/ExamController.php';
$u = require_role('teacher');
$exam = ExamController::owned((int)($_GET['exam'] ?? 0), $u);
if (!$exam) redirect('pages/teacher/exams.php');
$att = rows("SELECT a.*, u.name, u.email FROM exam_attempts a JOIN users u ON u.id = a.student_id
             WHERE a.exam_id = ? AND a.status <> 'in_progress' ORDER BY a.percentage DESC", [$exam['id']]);
$pass = 0; $b = ['0–49' => 0, '50–69' => 0, '70–89' => 0, '90–100' => 0];
foreach ($att as $a) {
    if ($a['percentage'] >= $exam['pass_mark']) $pass++;
    $p = (float)$a['percentage'];
    $b[$p < 50 ? '0–49' : ($p < 70 ? '50–69' : ($p < 90 ? '70–89' : '90–100'))]++;
}
$avg = $att ? round(array_sum(array_column($att, 'percentage')) / count($att), 1) : 0;
$pageTitle = 'Results'; $charts = true;
include ROOT . '/includes/header.php';
?>
<div class="row between"><h1>Results — <?= e($exam['title']) ?></h1><a class="btn btn-light" href="<?= url('pages/teacher/exams.php') ?>">← Back</a></div>
<div class="stats">
  <div class="stat"><span>Submissions</span><strong><?= count($att) ?></strong></div>
  <div class="stat"><span>Average %</span><strong><?= e($avg) ?></strong></div>
  <div class="stat"><span>Passed (≥<?= (int)$exam['pass_mark'] ?>%)</span><strong><?= $pass ?></strong></div>
  <div class="stat"><span>Failed</span><strong><?= count($att) - $pass ?></strong></div>
</div>
<div class="grid-2">
  <section class="card"><h3>Score distribution</h3><?= chart('r1', chart_cfg('bar', array_keys($b), array_values($b), 'Students')) ?></section>
  <section class="card"><h3>Pass vs fail</h3><?= chart('r2', chart_cfg('doughnut', ['Passed', 'Failed'], [$pass, count($att) - $pass])) ?></section>
</div>
<section class="card"><table class="table"><thead><tr><th>Student</th><th>Email</th><th>Score</th><th>%</th><th>Result</th><th>Submitted</th></tr></thead><tbody>
  <?php foreach ($att as $a): $ok = $a['percentage'] >= $exam['pass_mark']; ?>
    <tr><td><?= e($a['name']) ?></td><td><?= e($a['email']) ?></td><td><?= e($a['score']) ?>/<?= e($a['total_marks']) ?></td><td><?= e($a['percentage']) ?></td>
      <td><span class="badge <?= $ok ? 'b-ok' : 'b-bad' ?>"><?= $ok ? 'Passed' : 'Failed' ?><?= $a['status'] === 'expired' ? ' (timed out)' : '' ?></span></td><td><?= e($a['submitted_at']) ?></td></tr>
  <?php endforeach; if (!$att): ?><tr><td colspan="6" class="muted">No submissions yet.</td></tr><?php endif; ?>
</tbody></table></section>
<?php include ROOT . '/includes/footer.php'; ?>
