
<?php

define('APP_NAME', 'Examly');

define('DB_HOST', getenv('DB_HOST'));
define('DB_PORT', getenv('DB_PORT') ?: '3306');
define('DB_NAME', getenv('DB_NAME'));
define('DB_USER', getenv('DB_USERNAME'));
define('DB_PASS', getenv('DB_PASSWORD'));

define('DB_CHARSET', 'utf8mb4');

define('BASE_URL', '');

date_default_timezone_set('Europe/Belgrade');

