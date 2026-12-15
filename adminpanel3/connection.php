<?php
// ZUFÉ admin database connection (same settings as the storefront).
$con = mysqli_connect(
    getenv('ZUFE_DB_HOST') ?: 'localhost',
    getenv('ZUFE_DB_USER') ?: 'root',
    getenv('ZUFE_DB_PASS') ?: '',
    getenv('ZUFE_DB_NAME') ?: 'adminpanel',
    (int) (getenv('ZUFE_DB_PORT') ?: 3306)
);
if ($con) {
    mysqli_set_charset($con, 'utf8mb4');
} else {
    http_response_code(500);
    die('ZUFÉ database connection failed. Check that MySQL is running and the adminpanel database has been imported.');
}
