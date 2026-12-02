<?php
// ============================================================
// MINI-PROJET : Gestion des Enseignements Universitaires
// config.php - Configuration et connexion Oracle
// ISSAT Sousse - AU 2025-2026
// ============================================================

define('DB_HOST', 'localhost');      // Adapter à votre hébergement cloud
define('DB_PORT', '1521');
define('DB_SERVICE', 'XEPDB1');      // ex: XE, ORCL, XEPDB1
define('DB_USER', 'gestion_ens');
define('DB_PASS', 'gestion123');    // Changer en production

/**
 * Retourne une connexion Oracle PDO
 */
function getConnection(): PDO {
    static $conn = null;
    if ($conn === null) {
        $dsn = 'oci:dbname=//' . DB_HOST . ':' . DB_PORT . '/' . DB_SERVICE . ';charset=AL32UTF8';
        try {
            $conn = new PDO($dsn, DB_USER, DB_PASS, [
                PDO::ATTR_ERRMODE            => PDO::ERRMODE_EXCEPTION,
                PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
            ]);
        } catch (PDOException $e) {
            die(json_encode(['error' => 'Connexion DB échouée: ' . $e->getMessage()]));
        }
    }
    return $conn;
}

/**
 * Exécute une requête et retourne tous les résultats
 */
function fetchAll(string $sql, array $params = []): array {
    $stmt = getConnection()->prepare($sql);
    $stmt->execute($params);
    return $stmt->fetchAll();
}

/**
 * Exécute une requête et retourne une seule ligne
 */
function fetchOne(string $sql, array $params = []): ?array {
    $stmt = getConnection()->prepare($sql);
    $stmt->execute($params);
    return $stmt->fetch() ?: null;
}

/**
 * Exécute une requête sans retour de données
 */
function execute(string $sql, array $params = []): bool {
    $stmt = getConnection()->prepare($sql);
    return $stmt->execute($params);
}

/**
 * Retourne une réponse JSON
 */
function jsonResponse(mixed $data, int $code = 200): void {
    http_response_code($code);
    header('Content-Type: application/json; charset=utf-8');
    echo json_encode($data, JSON_UNESCAPED_UNICODE | JSON_PRETTY_PRINT);
    exit;
}
