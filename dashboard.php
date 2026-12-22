<?php
require __DIR__ . '/../../includes/bootstrap.php';
$u = require_role('teacher');
$id = $u['id'];
$stats = [
    'My exams'  => scalar('SELECT COUNT(*) FROM exams WHERE teacher_id = ?', [$id]),
    'Published' => scalar("SELECT COUNT(*) FROM exams WHERE teacher_id = ? AND status = 'published'", [$id]),
    'Submissions' => scalar("SELECT COUNT(*) FROM exam_attempts a JOIN exams e ON e.id = a.exam_id WHERE e.teacher_id = ? AND a.status <> 'in_progress'", [$id]),
    'Avg score %' => scalar("SELECT COALESCE(ROUND(AVG(a.percentage),1),0) FROM exam_attempts a JOIN exams e ON e.id = a.exam_id WHERE e.teacher_id = ? AND a.status <> 'in_progress'", [$id]),
];
$avg = rows("SELECT e.title, ROUND(AVG(a.percentage),1) p FROM exams e JOIN exam_attempts a ON a.exam_id = e.id
             WHERE e.teacher_id = ? AND a.status <> 'in_progress' GROUP BY e.id ORDER BY e.title", [$id]);
$pf = row("SELECT COALESCE(SUM(a.percentage >= e.pass_mark),0) pass, COALESCE(SUM(a.percentage < e.pass_mark),0) fail
           FROM exam_attempts a JOIN exams e ON e.id = a.exam_id WHERE e.teacher_id = ? AND a.status <> 'in_progress'", [$id]);
$recent = rows("SELECT a.*, u.name, e.title FROM exam_attempts a JOIN exams e ON e.id = a.exam_id JOIN users u ON u.id = a.student_id
                WHERE e.teacher_id = ? AND a.status <> 'in_progress' ORDER BY a.submitted_at DESC LIMIT 6", [$id]);
$pageTitle = 'Teacher dashboard'; $charts = true;
include ROOT . '/includes/header.php';
?>
<h1>Welcome, <?= e($u['name']) ?></h1>
<div class="stats">
  <?php foreach ($stats as $k => $v): ?><div class="stat"><span><?= e($k) ?></span><strong><?= e($v) ?></strong></div><?php endforeach; ?>
</div>
<div class="grid-2">
  <section class="card"><h3>Average score per exam (%)</h3><?= chart('t1', chart_cfg('bar', array_column($avg, 'title'), array_column($avg, 'p'), 'Avg %')) ?></section>
  <section class="card"><h3>Pass vs fail</h3><?= chart('t2', chart_cfg('doughnut', ['Passed', 'Failed'], [$pf['pass'], $pf['fail']])) ?></section>
</div>
<section class="card"><h3>Latest submissions</h3>
  <table class="table"><thead><tr><th>Student</th><th>Exam</th><th>Score</th><th>Submitted</th></tr></thead><tbody>
  <?php foreach ($recent as $r): ?>
    <tr><td><?= e($r['name']) ?></td><td><?= e($r['title']) ?></td><td><?= e($r['score']) ?>/<?= e($r['total_marks']) ?> (<?= e($r['percentage']) ?>%)</td><td><?= e($r['submitted_at']) ?></td></tr>
  <?php endforeach; if (!$recent): ?><tr><td colspan="4" class="muted">No submissions yet.</td></tr><?php endif; ?>
  </tbody></table></section>
<?php include ROOT . '/includes/footer.php'; ?>
