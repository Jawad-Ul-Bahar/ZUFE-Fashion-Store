<?php
// ZUFÉ database connection.
// Defaults match a standard local XAMPP install. Override any value with
// environment variables (see .env.example) instead of editing credentials
// into this file.
$zufeDbHost = getenv('ZUFE_DB_HOST') ?: 'localhost';
$zufeDbUser = getenv('ZUFE_DB_USER') ?: 'root';
$zufeDbPass = getenv('ZUFE_DB_PASS') ?: '';
$zufeDbName = getenv('ZUFE_DB_NAME') ?: 'adminpanel';
$zufeDbPort = (int) (getenv('ZUFE_DB_PORT') ?: 3306);

$con = mysqli_connect($zufeDbHost, $zufeDbUser, $zufeDbPass, $zufeDbName, $zufeDbPort);

if (!$con) {
    http_response_code(500);
    die('ZUFÉ database connection failed. Check that MySQL is running and the '
        . 'adminpanel database has been imported (see README, "How to run").');
}

mysqli_set_charset($con, 'utf8mb4');
