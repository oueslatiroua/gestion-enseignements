<?php
require_once 'config.php';

try {
    $conn = getConnection();
    echo "✅ Connexion Oracle réussie !";
} catch (Exception $e) {
    echo "❌ Erreur : " . $e->getMessage();
}
?>