<?php
function e($v): string { return htmlspecialchars((string)$v, ENT_QUOTES, 'UTF-8'); }
function url(string $path = ''): string { return BASE_URL . '/' . ltrim($path, '/'); }
function redirect(string $path): never { header('Location: ' . url($path)); exit; }
function is_post(): bool { return $_SERVER['REQUEST_METHOD'] === 'POST'; }

function flash(?string $msg = null, string $type = 'success'): ?array
{
    if ($msg !== null) { $_SESSION['flash'] = [$msg, $type]; return null; }
    $f = $_SESSION['flash'] ?? null;
    unset($_SESSION['flash']);
    return $f;
}

function csrf_token(): string
{
    if (empty($_SESSION['csrf'])) $_SESSION['csrf'] = bin2hex(random_bytes(32));
    return $_SESSION['csrf'];
}
function csrf_field(): string { return '<input type="hidden" name="csrf" value="' . csrf_token() . '">'; }
function csrf_check(): void
{
    if (!hash_equals($_SESSION['csrf'] ?? '', (string)($_POST['csrf'] ?? ''))) {
        http_response_code(419);
        exit('Invalid or expired form token. Go back and reload the page.');
    }
}

// Build a Chart.js config (rendered by assets/js/charts.js)
function chart_cfg(string $type, array $labels, array $data, string $label = ''): array
{
    $p = ['#4f46e5', '#06b6d4', '#f59e0b', '#16a34a', '#ef4444', '#8b5cf6'];
    $round = in_array($type, ['doughnut', 'pie'], true);
    $ds = ['label' => $label, 'data' => array_map('floatval', $data)];
    if ($round) {
        $ds['backgroundColor'] = $p;
    } else {
        $ds['backgroundColor'] = $type === 'line' ? 'rgba(79,70,229,.15)' : '#4f46e5';
        $ds['borderColor'] = '#4f46e5';
        if ($type === 'line') { $ds['fill'] = true; $ds['tension'] = .35; }
    }
    $opt = ['maintainAspectRatio' => false, 'plugins' => ['legend' => ['display' => $round]]];
    if (!$round) $opt['scales'] = ['y' => ['beginAtZero' => true]];
    return ['type' => $type, 'data' => ['labels' => $labels, 'datasets' => [$ds]], 'options' => $opt];
}
function chart(string $id, array $cfg): string
{
    return '<div class="chart-box"><canvas id="' . e($id) . '" data-chart="' . e(json_encode($cfg)) . '"></canvas></div>';
}
