<?php
class ExamController
{
    /** Exam the user may manage (teachers: own exams, admins: any). */
    public static function owned(int $id, array $u): ?array
    {
        if ($u['role'] === 'admin') return row('SELECT * FROM exams WHERE id = ?', [$id]);
        return row('SELECT * FROM exams WHERE id = ? AND teacher_id = ?', [$id, $u['id']]);
    }

    /** Create/update exam. Returns an error message or redirects. */
    public static function save(array $u): ?string
    {
        csrf_check();
        $id    = (int)($_POST['id'] ?? 0);
        $title = trim($_POST['title'] ?? '');
        $desc  = trim($_POST['description'] ?? '');
        $subj  = (int)($_POST['subject_id'] ?? 0);
        $dur   = (int)($_POST['duration_minutes'] ?? 0);
        $pass  = (int)($_POST['pass_mark'] ?? -1);

        if ($title === '') return 'Title is required.';
        if (!scalar('SELECT COUNT(*) FROM subjects WHERE id = ?', [$subj])) return 'Choose a subject.';
        if ($dur < 1 || $dur > 300) return 'Duration must be 1–300 minutes.';
        if ($pass < 0 || $pass > 100) return 'Pass mark must be between 0 and 100.';

        if ($id) {
            if (!self::owned($id, $u)) return 'Exam not found.';
            run('UPDATE exams SET title=?, description=?, subject_id=?, duration_minutes=?, pass_mark=? WHERE id=?',
                [$title, $desc, $subj, $dur, $pass, $id]);
        } else {
            run('INSERT INTO exams (title, description, subject_id, teacher_id, duration_minutes, pass_mark) VALUES (?,?,?,?,?,?)',
                [$title, $desc, $subj, $u['id'], $dur, $pass]);
            $id = (int)db()->lastInsertId();
        }
        flash('Exam saved. Add or review its questions below.');
        redirect("pages/teacher/questions.php?exam=$id");
    }

    /** Publish/unpublish and delete (teacher + admin lists). */
    public static function action(array $u): void
    {
        csrf_check();
        $id   = (int)($_POST['id'] ?? 0);
        $a    = $_POST['action'] ?? '';
        $back = $u['role'] === 'admin' ? 'pages/admin/exams.php' : 'pages/teacher/exams.php';
        $exam = self::owned($id, $u);

        if (!$exam) {
            flash('Exam not found.', 'error');
        } elseif ($a === 'toggle') {
            if ($exam['status'] === 'draft' && !scalar('SELECT COUNT(*) FROM questions WHERE exam_id = ?', [$id])) {
                flash('Add at least one question before publishing.', 'error');
            } else {
                run("UPDATE exams SET status = IF(status = 'draft', 'published', 'draft') WHERE id = ?", [$id]);
                flash('Exam status updated.');
            }
        } elseif ($a === 'delete') {
            run('DELETE FROM exams WHERE id = ?', [$id]);
            flash('Exam deleted.');
        }
        redirect($back);
    }

    /** Add/delete a question. Returns an error message or redirects. */
    public static function question(array $u, int $examId): ?string
    {
        csrf_check();
        if (!self::owned($examId, $u)) return 'Exam not found.';
        $back = "pages/teacher/questions.php?exam=$examId";

        if (($_POST['action'] ?? '') === 'delete') {
            run('DELETE FROM questions WHERE id = ? AND exam_id = ?', [(int)($_POST['id'] ?? 0), $examId]);
            flash('Question deleted.');
            redirect($back);
        }
        $text = trim($_POST['question_text'] ?? '');
        $opts = [trim($_POST['option_a'] ?? ''), trim($_POST['option_b'] ?? ''), trim($_POST['option_c'] ?? ''), trim($_POST['option_d'] ?? '')];
        $ok   = $_POST['correct_option'] ?? '';
        $marks = (int)($_POST['marks'] ?? 1);
        if ($text === '' || in_array('', $opts, true)) return 'Fill in the question and all four options.';
        if (!in_array($ok, ['A', 'B', 'C', 'D'], true)) return 'Select the correct option.';
        if ($marks < 1 || $marks > 100) return 'Marks must be 1–100.';
        run('INSERT INTO questions (exam_id, question_text, option_a, option_b, option_c, option_d, correct_option, marks) VALUES (?,?,?,?,?,?,?,?)',
            [$examId, $text, $opts[0], $opts[1], $opts[2], $opts[3], $ok, $marks]);
        flash('Question added.');
        redirect($back);
    }
}
