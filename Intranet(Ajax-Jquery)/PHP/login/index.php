<?php
// Datubasera konexio ezarpenak
$host    = 'localhost';
$db      = 'core_intranet';
$user    = 'root';
$pass    = '';
$charset = 'utf8mb4';

// Data Source Name (DSN)
$dsn = "mysql:host=$host;dbname=$db;charset=$charset";
$options = [
    PDO::ATTR_ERRMODE            => PDO::ERRMODE_EXCEPTION,
    PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
    PDO::ATTR_EMULATE_PREPARES   => false,
];

try {
    // konexioa ezarri
    $pdo = new PDO($dsn, $user, $pass, $options);

    // Irakurri js-tik bidali duguna
    $raw   = stripslashes($_POST['param']);
    $param = json_decode($raw);

    // Prozedura exekutatu
    $sql  = "CALL sp_login(:username)";
    $stmt = $pdo->prepare($sql);
    $stmt->bindParam(':username', $param->username);
    $stmt->execute();

    $datuak = $stmt->fetch();

    header('Content-Type: application/json; charset=utf-8');
    if ($datuak && ($param->password === $datuak['pasahitza_hash'] || password_verify($param->password, $datuak['pasahitza_hash']))) {
        echo json_encode(['msg' => 'success', 'data' => $datuak], JSON_PRETTY_PRINT);
    } else {
        echo json_encode(['msg' => 'Error: Erabiltzaile edo pasahitz okerra.', 'data' => 0], JSON_PRETTY_PRINT);
    }
} catch (\PDOException $e) {
    http_response_code(500);
    header('Content-Type: application/json; charset=utf-8');
    echo json_encode(['msg' => 'error', 'data' => 0]);
    exit();
}
?>