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

    // prestatu sql sekuentzia erregistroa borratzeko
    $sql  = "CALL sp_delete_iruzkina(:id)";
    $stmt = $pdo->prepare($sql);
    $stmt->bindParam(':id', $param->id, PDO::PARAM_INT);
    $stmt->execute();

    $rowsAffected = $stmt->rowCount();
    if ($rowsAffected > 0) {
        $returnValue = ['msg' => "Success: Deleted $rowsAffected comment(s)."];
    } else {
        $returnValue = ['msg' => "Fail: No comment found with ID " . $param->id . " to delete."];
    }

    header('Content-Type: application/json; charset=utf-8');
    echo json_encode($returnValue);
} catch (\PDOException $e) {
    http_response_code(500);
    header('Content-Type: application/json; charset=utf-8');
    echo json_encode(['msg' => 'error']);
    exit();
}
?>
