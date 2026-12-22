<?php
class AttemptController
{
    public static function start(array $u): void
    {
        csrf_check();
        $exam = row("SELECT * FROM exams WHERE id = ? AND status = 'published'", [(int)($_POST['exam_id'] ?? 0)]);
        if (!$exam || !scalar('SELECT COUNT(*) FROM questions WHERE exam_id = ?', [$exam['id']])) {
            flash('That exam is not available.', 'error');
            redirect('pages/student/exams.php');
        }
        $a = row('SELECT * FROM exam_attempts WHERE exam_id = ? AND student_id = ?', [$exam['id'], $u['id']]);
        if (!$a) {
            run("INSERT INTO exam_attempts (exam_id, student_id, started_at, status) VALUES (?, ?, NOW(), 'in_progress')", [$exam['id'], $u['id']]);
            $a = ['id' => (int)db()->lastInsertId(), 'status' => 'in_progress'];
        }
        if ($a['status'] === 'in_progress') redirect('pages/student/take.php?attempt=' . $a['id']);
        flash('You have already taken this exam.', 'error');
        redirect('pages/student/result.php?attempt=' . $a['id']);
    }

    /** Server-side timing + grading. $force = time already expired, no answers accepted. */
    public static function submit(array $u, int $attemptId, bool $force = false): never
    {
        $att = row("SELECT a.*, TIMESTAMPDIFF(SECOND, NOW(), DATE_ADD(a.started_at, INTERVAL e.duration_minutes MINUTE)) AS remaining
                    FROM exam_attempts a JOIN exams e ON e.id = a.exam_id
                    WHERE a.id = ? AND a.student_id = ? AND a.status = 'in_progress'", [$attemptId, $u['id']]);
        if (!$att) redirect('pages/student/dashboard.php');

        $late = $force || (int)$att['remaining'] < -120;      // 2-minute grace for network delay
        $post = is_array($_POST['q'] ?? null) ? $_POST['q'] : [];
        $qs   = rows('SELECT id, marks, correct_option FROM questions WHERE exam_id = ?', [$att['exam_id']]);

        $pdo = db();
        $pdo->beginTransaction();
        $score = 0; $total = 0;
        foreach ($qs as $q) {
            $total += (int)$q['marks'];
            $sel = $post[$q['id']] ?? null;
            if ($late || !in_array($sel, ['A', 'B', 'C', 'D'], true)) $sel = null;
            $ok = $sel !== null && $sel === $q['correct_option'];
            if ($ok) $score += (int)$q['marks'];
            run('INSERT INTO answers (attempt_id, question_id, selected_option, is_correct) VALUES (?,?,?,?)',
                [$attemptId, $q['id'], $sel, (int)$ok]);
        }
        $pct = $total ? round($score * 100 / $total, 2) : 0;
        run('UPDATE exam_attempts SET submitted_at = NOW(), score = ?, total_marks = ?, percentage = ?, status = ? WHERE id = ?',
            [$score, $total, $pct, $late ? 'expired' : 'submitted', $attemptId]);
        $pdo->commit();

        flash($late ? 'Time ran out — your exam was closed.' : 'Exam submitted successfully.', $late ? 'error' : 'success');
        redirect("pages/student/result.php?attempt=$attemptId");
    }
}
