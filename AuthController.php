<?php
class AuthController
{
    /** Returns an error message, or redirects on success. */
    public static function login(): ?string
    {
        csrf_check();
        $email = strtolower(trim($_POST['email'] ?? ''));
        $pass  = (string)($_POST['password'] ?? '');
        $u = row('SELECT * FROM users WHERE email = ?', [$email]);
        if (!$u || !password_verify($pass, $u['password'])) return 'Invalid email or password.';
        if ($u['status'] !== 'active') return 'This account has been disabled.';
        session_regenerate_id(true);
        $_SESSION['user'] = ['id' => (int)$u['id'], 'name' => $u['name'], 'email' => $u['email'], 'role' => $u['role']];
        redirect(home_for($u['role']));
    }

    public static function register(): ?string
    {
        csrf_check();
        $name  = trim($_POST['name'] ?? '');
        $email = strtolower(trim($_POST['email'] ?? ''));
        $pass  = (string)($_POST['password'] ?? '');
        if ($name === '' || !filter_var($email, FILTER_VALIDATE_EMAIL)) return 'Enter your name and a valid email.';
        if (strlen($pass) < 8) return 'Password must be at least 8 characters.';
        if (scalar('SELECT COUNT(*) FROM users WHERE email = ?', [$email])) return 'That email is already registered.';
        run("INSERT INTO users (name, email, password, role) VALUES (?, ?, ?, 'student')",
            [$name, $email, password_hash($pass, PASSWORD_DEFAULT)]);
        flash('Account created — you can sign in now.');
        redirect('pages/login.php');
    }

    public static function logout(): never
    {
        $_SESSION = [];
        session_destroy();
        header('Location: ' . url('pages/login.php'));
        exit;
    }
}
