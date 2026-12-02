<?php
// ============================================================
// MINI-PROJET : Gestion des Enseignements Universitaires
// api.php - Backend REST (Oracle + PL/SQL)
// ISSAT Sousse - AU 2025-2026
// ============================================================

require_once 'config.php';

header('Access-Control-Allow-Origin: *');
header('Content-Type: application/json; charset=utf-8');

// Récupérer l'action
$action = '';
if ($_SERVER['REQUEST_METHOD'] === 'GET') {
    $action = $_GET['action'] ?? '';
} else {
    $body   = json_decode(file_get_contents('php://input'), true) ?? [];
    $action = $body['action'] ?? '';
}

// Convertir les clés d'un tableau en minuscules
function lowercaseKeys(array $row): array {
    return array_combine(array_map('strtolower', array_keys($row)), array_values($row));
}

try {
    switch ($action) {

        // --------------------------------------------------
        // Statistiques tableau de bord
        // --------------------------------------------------
        case 'stats':
            $row = fetchOne("
                SELECT
                  (SELECT COUNT(*) FROM MODULE)     AS NB_MODULES,
                  (SELECT COUNT(*) FROM ENSEIGNANT) AS NB_ENSEIGNANTS,
                  (SELECT COUNT(*) FROM GROUPE)     AS NB_GROUPES,
                  (SELECT COUNT(*) FROM SEANCE)     AS NB_SEANCES,
                  (SELECT COUNT(*) FROM SALLE)      AS NB_SALLES
                FROM DUAL
            ");
            jsonResponse(lowercaseKeys($row));

        // --------------------------------------------------
        // Liste des modules (via VW_MODULES_DETAILS)
        // --------------------------------------------------
        case 'modules':
            $rows = fetchAll("
                SELECT code_module, intitule, coefficient,
                       vol_total, vol_cm, vol_td, vol_tp,
                       nom_niveau, nom_filiere, nb_seances_planifiees
                FROM   VW_MODULES_DETAILS
                ORDER  BY nom_filiere, nom_niveau, code_module
            ");
            jsonResponse(array_map('lowercaseKeys', $rows));

        // --------------------------------------------------
        // Planning (groupe / enseignant / salle)
        // --------------------------------------------------
        case 'planning':
            $type = $_GET['type'] ?? 'groupe';
            $code = trim($_GET['code'] ?? '');
            if (empty($code)) { jsonResponse(['error' => 'Code manquant'], 400); }

            $condition = match($type) {
                'groupe'     => 'code_groupe = :code',
                'enseignant' => 'enseignant LIKE :code',
                'salle'      => 'code_salle = :code',
                default      => 'code_groupe = :code',
            };
            $param = $type === 'enseignant' ? "%$code%" : $code;

            $rows = fetchAll("
                SELECT jour_semaine, heure_debut, heure_fin, type_seance,
                       code_module, module_intitule, enseignant,
                       code_salle, code_groupe
                FROM   VW_PLANNING_COMPLET
                WHERE  $condition
                ORDER  BY DECODE(jour_semaine,'LUNDI',1,'MARDI',2,'MERCREDI',3,'JEUDI',4,'VENDREDI',5,'SAMEDI',6),
                          heure_debut
            ", [':code' => $param]);
            jsonResponse(array_map('lowercaseKeys', $rows));

        // --------------------------------------------------
        // Salles libres sur un créneau
        // --------------------------------------------------
        case 'salles_libres':
            $jour = strtoupper(trim($_GET['jour'] ?? ''));
            $hdeb = trim($_GET['hdeb'] ?? '');
            $hfin = trim($_GET['hfin'] ?? '');
            if (!$jour || !$hdeb || !$hfin) { jsonResponse(['error' => 'Paramètres manquants'], 400); }

            $rows = fetchAll("
                SELECT code_salle, nom_salle, type_salle, capacite
                FROM   SALLE
                WHERE  fn_salle_libre(id_salle, :jour, :hdeb, :hfin) = 1
                ORDER  BY type_salle, capacite
            ", [':jour' => $jour, ':hdeb' => $hdeb, ':hfin' => $hfin]);
            jsonResponse(array_map('lowercaseKeys', $rows));

        // --------------------------------------------------
        // Occupation des salles
        // --------------------------------------------------
        case 'occupation_salles':
            $rows = fetchAll("
                SELECT code_salle, nom_salle, type_salle, capacite,
                       nb_seances, taux_occupation_pct
                FROM   VW_OCCUPATION_SALLES
                ORDER  BY taux_occupation_pct DESC
            ");
            jsonResponse(array_map('lowercaseKeys', $rows));

        // --------------------------------------------------
        // Charge horaire des enseignants
        // --------------------------------------------------
        case 'charge_enseignants':
            $rows = fetchAll("
                SELECT matricule, enseignant, type_ens,
                       heures_planifiees, quota_horaire,
                       taux_charge_pct, heures_restantes
                FROM   VW_CHARGE_ENSEIGNANTS
                ORDER  BY taux_charge_pct DESC
            ");
            jsonResponse(array_map('lowercaseKeys', $rows));

        // --------------------------------------------------
        // Ajouter une séance (appel PL/SQL)
        // --------------------------------------------------
        case 'ajouter_seance':
            $required = ['id_module','id_enseignant','id_salle','id_groupe','type_seance','jour','hdeb','hfin','sdeb','sfin'];
            foreach ($required as $f) {
                if (empty($body[$f])) { jsonResponse(['error' => "Champ manquant : $f"], 400); }
            }

            $pdo = getConnection();

            $sql = "BEGIN
                      PKG_SEANCES.pr_ajouter_seance(
                        p_id_module     => :mod,
                        p_id_enseignant => :ens,
                        p_id_salle      => :salle,
                        p_id_groupe     => :grp,
                        p_type_seance   => :type,
                        p_jour          => :jour,
                        p_hdeb          => :hdeb,
                        p_hfin          => :hfin,
                        p_sdeb          => TO_DATE(:sdeb,'DD/MM/YYYY'),
                        p_sfin          => TO_DATE(:sfin,'DD/MM/YYYY')
                      );
                    END;";

            $stmt = $pdo->prepare($sql);
            $stmt->execute([
                ':mod'   => (int)$body['id_module'],
                ':ens'   => (int)$body['id_enseignant'],
                ':salle' => (int)$body['id_salle'],
                ':grp'   => (int)$body['id_groupe'],
                ':type'  => $body['type_seance'],
                ':jour'  => $body['jour'],
                ':hdeb'  => $body['hdeb'],
                ':hfin'  => $body['hfin'],
                ':sdeb'  => $body['sdeb'],
                ':sfin'  => $body['sfin'],
            ]);

            jsonResponse(['success' => true, 'message' => 'Séance ajoutée avec succès.']);

        // --------------------------------------------------
        // Modifier salle ou enseignant d'une séance
        // --------------------------------------------------
        case 'modifier_seance':
            $id_seance     = $body['id_seance'] ?? null;
            $id_salle      = $body['id_salle'] ?? null;
            $id_enseignant = $body['id_enseignant'] ?? null;
            if (!$id_seance) { jsonResponse(['error' => 'id_seance manquant'], 400); }

            $pdo  = getConnection();
            $stmt = $pdo->prepare("BEGIN PKG_SEANCES.pr_modifier_seance(:id, :salle, :ens); END;");
            $stmt->execute([
                ':id'    => (int)$id_seance,
                ':salle' => $id_salle  ? (int)$id_salle  : null,
                ':ens'   => $id_enseignant ? (int)$id_enseignant : null,
            ]);
            jsonResponse(['success' => true]);

        // --------------------------------------------------
        // Supprimer une séance
        // --------------------------------------------------
        case 'supprimer_seance':
            $id = $body['id_seance'] ?? null;
            if (!$id) { jsonResponse(['error' => 'id_seance manquant'], 400); }
            $pdo  = getConnection();
            $stmt = $pdo->prepare("BEGIN PKG_SEANCES.pr_supprimer_seance(:id); END;");
            $stmt->execute([':id' => (int)$id]);
            jsonResponse(['success' => true]);

        // --------------------------------------------------
        // Charge horaire d'un enseignant (nombre)
        // --------------------------------------------------
        case 'charge_enseignant':
            $id  = $_GET['id'] ?? null;
            if (!$id) { jsonResponse(['error' => 'id manquant'], 400); }
            $row = fetchOne(
                "SELECT fn_charge_horaire_enseignant(:id) AS HEURES FROM DUAL",
                [':id' => (int)$id]
            );
            jsonResponse(lowercaseKeys($row));

        // --------------------------------------------------
        // Action inconnue
        // --------------------------------------------------
        default:
            jsonResponse(['error' => "Action '$action' inconnue"], 400);
    }

} catch (PDOException $e) {
    $msg = $e->getMessage();
    if (preg_match('/ORA-\d+: (.+?)(?:\n|$)/s', $msg, $m)) {
        $msg = $m[1];
    }
    jsonResponse(['error' => $msg], 500);
} catch (Throwable $e) {
    jsonResponse(['error' => $e->getMessage()], 500);
}