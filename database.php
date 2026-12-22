
<?php

function db(): PDO
{
    static $pdo = null;

    if ($pdo === null) {

        $host = DB_HOST;
        $port = DB_PORT;
        $name = DB_NAME;
        $user = DB_USER;
        $pass = DB_PASS;

        $dsn = "mysql:host={$host};port={$port};dbname={$name};charset=" . DB_CHARSET;

        try {
            $pdo = new PDO($dsn, $user, $pass, [
                PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
                PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
                PDO::ATTR_EMULATE_PREPARES => false,
            ]);

        } catch (PDOException $e) {
            error_log("Database error: " . $e->getMessage());
            http_response_code(500);
            exit('Database connection failed. Check Wasmer database settings.');
        }
    }

    return $pdo;
}



function rows(string $sql, array $p = []): array
{
    $s = db()->prepare($sql);
    $s->execute($p);
    return $s->fetchAll();
}

function row(string $sql, array $p = []): ?array
{
    $s = db()->prepare($sql);
    $s->execute($p);
    $r = $s->fetch();
    return $r ?: null;
}

function scalar(string $sql, array $p = [])
{
    $s = db()->prepare($sql);
    $s->execute($p);
    return $s->fetchColumn();
}

function run(string $sql, array $p = []): int
{
    $s = db()->prepare($sql);
    $s->execute($p);
    return $s->rowCount();
}
