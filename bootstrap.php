<?php
declare(strict_types=1);
define('ROOT', dirname(__DIR__));
require ROOT . '/config/config.php';
require ROOT . '/config/database.php';

session_set_cookie_params(['httponly' => true, 'samesite' => 'Lax']);
session_start();

require ROOT . '/includes/helpers.php';
require ROOT . '/includes/auth.php';
