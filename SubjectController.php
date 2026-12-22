<?php
class SubjectController
{
    public static function handle(): void
    {
        if (!is_post()) return;
        csrf_check();
        $a = $_POST['action'] ?? '';
        try {
            if ($a === 'create') {
                $name = trim($_POST['name'] ?? '');
                if ($name === '') { flash('Subject name is required.', 'error'); }
                else {
                    run('INSERT INTO subjects (name, description) VALUES (?, ?)', [$name, trim($_POST['description'] ?? '')]);
                    flash('Subject added.');
                }
            } elseif ($a === 'delete') {
                run('DELETE FROM subjects WHERE id = ?', [(int)($_POST['id'] ?? 0)]);
                flash('Subject deleted.');
            }
        } catch (PDOException $e) {
            flash('Could not save: the name already exists, or the subject is used by an exam.', 'error');
        }
        redirect('pages/admin/subjects.php');
    }
}
