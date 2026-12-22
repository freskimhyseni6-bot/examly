<?php
function current_user(): ?array { return $_SESSION['user'] ?? null; }
function home_for(string $role): string { return "pages/$role/dashboard.php"; }

function require_role(string ...$roles): array
{
    $u = current_user();
    if (!$u) redirect('pages/login.php');
    if (!in_array($u['role'], $roles, true)) {
        http_response_code(403);
        exit('403 — You do not have access to this page.');
    }
    return $u;
}
