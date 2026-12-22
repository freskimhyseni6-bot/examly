<?php
class UserController
{
    public static function handle(array $me): void
    {
        if (!is_post()) return;
        csrf_check();
        $a  = $_POST['action'] ?? '';
        $id = (int)($_POST['id'] ?? 0);

        if ($a === 'create') {
            $name  = trim($_POST['name'] ?? '');
            $email = strtolower(trim($_POST['email'] ?? ''));
            $role  = $_POST['role'] ?? '';
            $pass  = (string)($_POST['password'] ?? '');
            if ($name === '' || !filter_var($email, FILTER_VALIDATE_EMAIL)
                || !in_array($role, ['admin', 'teacher', 'student'], true) || strlen($pass) < 8) {
                flash('Enter a name, valid email, role and a password of 8+ characters.', 'error');
            } elseif (scalar('SELECT COUNT(*) FROM users WHERE email = ?', [$email])) {
                flash('That email already exists.', 'error');
            } else {
                run('INSERT INTO users (name, email, password, role) VALUES (?, ?, ?, ?)',
                    [$name, $email, password_hash($pass, PASSWORD_DEFAULT), $role]);
                flash('User created.');
            }
        } elseif ($id === $me['id']) {
            flash('You cannot change your own account here.', 'error');
        } elseif ($a === 'toggle') {
            run("UPDATE users SET status = IF(status = 'active', 'disabled', 'active') WHERE id = ?", [$id]);
            flash('Status updated.');
        } elseif ($a === 'delete') {
            run('DELETE FROM users WHERE id = ?', [$id]);
            flash('User deleted.');
        }
        redirect('pages/admin/users.php');
    }
}
