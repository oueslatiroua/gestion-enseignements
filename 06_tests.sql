-- ============================================================
-- MINI-PROJET : Gestion des Enseignements Universitaires
-- Fichier 6 : Tests et démonstrations PL/SQL
-- ISSAT Sousse - AU 2025-2026
-- ============================================================

SET SERVEROUTPUT ON SIZE UNLIMITED;

-- ============================================================
-- TEST 1 : Charge horaire d'un enseignant (procédure curseur)
-- ============================================================
PROMPT =====================================================
PROMPT TEST 1 : Charge horaire ENS001 (Ben Ali Mohamed)
PROMPT =====================================================
BEGIN
  PKG_SEANCES.pr_charge_enseignant(1);
END;
/

-- ============================================================
-- TEST 2 : Fonctions de disponibilité
-- ============================================================
PROMPT =====================================================
PROMPT TEST 2 : Fonctions de disponibilité
PROMPT =====================================================
DECLARE
  v_dispo BOOLEAN;
BEGIN
  -- Enseignant 1 est occupé LUNDI 08:00-09:30 → doit retourner FALSE
  v_dispo := PKG_SEANCES.fn_enseignant_disponible(1,'LUNDI','08:00','09:30');
  IF v_dispo THEN
    DBMS_OUTPUT.PUT_LINE('[ENS01 LUNDI 08:00] Disponible : OUI (inattendu !)');
  ELSE
    DBMS_OUTPUT.PUT_LINE('[ENS01 LUNDI 08:00] Disponible : NON (correct)');
  END IF;

  -- Enseignant 1 est libre LUNDI 14:00-15:30 → doit retourner TRUE
  v_dispo := PKG_SEANCES.fn_enseignant_disponible(1,'LUNDI','14:00','15:30');
  IF v_dispo THEN
    DBMS_OUTPUT.PUT_LINE('[ENS01 LUNDI 14:00] Disponible : OUI (correct)');
  ELSE
    DBMS_OUTPUT.PUT_LINE('[ENS01 LUNDI 14:00] Disponible : NON (inattendu !)');
  END IF;

  -- Salle LINFO1 (id=6) compatible TP → TRUE
  v_dispo := PKG_SEANCES.fn_salle_compatible(6, 'TP');
  DBMS_OUTPUT.PUT_LINE('[LINFO1 compatible TP] : ' || CASE WHEN v_dispo THEN 'OUI (correct)' ELSE 'NON' END);

  -- Salle ORDINAIRE (id=1) compatible TP → FALSE
  v_dispo := PKG_SEANCES.fn_salle_compatible(1, 'TP');
  DBMS_OUTPUT.PUT_LINE('[A101 compatible TP]   : ' || CASE WHEN v_dispo THEN 'OUI' ELSE 'NON (correct)' END);
END;
/

-- ============================================================
-- TEST 3 : Fonctions autonomes
-- ============================================================
PROMPT =====================================================
PROMPT TEST 3 : Fonctions autonomes
PROMPT =====================================================
DECLARE
  v_vol   NUMBER;
  v_heures NUMBER;
  v_seances NUMBER;
BEGIN
  -- Volume horaire total du module INFO301 (21+21+21=63)
  v_vol := fn_volume_horaire_module(1);
  DBMS_OUTPUT.PUT_LINE('Volume horaire INFO301 : ' || v_vol || 'h (attendu: 63h)');

  -- Charge ENS001
  v_heures := fn_charge_horaire_enseignant(1);
  DBMS_OUTPUT.PUT_LINE('Charge ENS001 : ' || v_heures || 'h planifiées');

  -- Nb séances groupe L2INFO-TD1 (id=2) pour lundi 15/09/2025
  v_seances := fn_seances_groupe_semaine(2, TO_DATE('15/09/2025','DD/MM/YYYY'));
  DBMS_OUTPUT.PUT_LINE('Séances L2INFO-TD1 semaine 15/09 : ' || v_seances);

  -- Salle AMPHI1 (id=4) libre LUNDI 08:00 → doit être 0 (occupée)
  DBMS_OUTPUT.PUT_LINE('AMPHI1 libre LUNDI 08:00 : ' || fn_salle_libre(4,'LUNDI','08:00','09:30'));

  -- Salle AMPHI1 libre LUNDI 14:00 → doit être 1
  DBMS_OUTPUT.PUT_LINE('AMPHI1 libre LUNDI 14:00 : ' || fn_salle_libre(4,'LUNDI','14:00','15:30'));

  -- Nombre de modules pour ENS001
  DBMS_OUTPUT.PUT_LINE('Nb modules ENS001 : ' || fn_nb_modules_enseignant(1));
END;
/

-- ============================================================
-- TEST 4 : Ajout séance valide
-- ============================================================
PROMPT =====================================================
PROMPT TEST 4 : Ajout d''une séance valide (doit réussir)
PROMPT =====================================================
BEGIN
  -- INFO302 TD2 - Mercredi 09:30-11:00, Salle A101, L2INFO-TD2 (id=3), ENS002 (id=2)
  PKG_SEANCES.pr_ajouter_seance(
    p_id_module     => 2,
    p_id_enseignant => 2,
    p_id_salle      => 1,
    p_id_groupe     => 3,
    p_type_seance   => 'TD',
    p_jour          => 'MERCREDI',
    p_hdeb          => '09:30',
    p_hfin          => '11:00',
    p_sdeb          => TO_DATE('15/09/2025','DD/MM/YYYY'),
    p_sfin          => TO_DATE('31/01/2026','DD/MM/YYYY')
  );
END;
/

-- ============================================================
-- TEST 5 : Conflit d'enseignant (doit échouer)
-- ============================================================
PROMPT =====================================================
PROMPT TEST 5 : Conflit enseignant (doit échouer)
PROMPT =====================================================
BEGIN
  PKG_SEANCES.pr_ajouter_seance(
    p_id_module     => 3,
    p_id_enseignant => 1,          -- ENS001 déjà planifié LUNDI 08:00-09:30
    p_id_salle      => 8,
    p_id_groupe     => 4,
    p_type_seance   => 'TD',
    p_jour          => 'LUNDI',
    p_hdeb          => '08:30',    -- chevauchement !
    p_hfin          => '10:00',
    p_sdeb          => TO_DATE('15/09/2025','DD/MM/YYYY'),
    p_sfin          => TO_DATE('31/01/2026','DD/MM/YYYY')
  );
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('Erreur capturée (attendue) : ' || SQLERRM);
END;
/

-- ============================================================
-- TEST 6 : TP dans salle non laboratoire (doit échouer)
-- ============================================================
PROMPT =====================================================
PROMPT TEST 6 : TP dans salle ordinaire (doit échouer)
PROMPT =====================================================
BEGIN
  PKG_SEANCES.pr_ajouter_seance(
    p_id_module     => 1,
    p_id_enseignant => 1,
    p_id_salle      => 1,          -- A101 = ORDINAIRE, pas labo !
    p_id_groupe     => 7,
    p_type_seance   => 'TP',
    p_jour          => 'JEUDI',
    p_hdeb          => '14:00',
    p_hfin          => '15:30',
    p_sdeb          => TO_DATE('15/09/2025','DD/MM/YYYY'),
    p_sfin          => TO_DATE('31/01/2026','DD/MM/YYYY')
  );
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('Erreur capturée (attendue) : ' || SQLERRM);
END;
/

-- ============================================================
-- TEST 7 : Modification d'une séance
-- ============================================================
PROMPT =====================================================
PROMPT TEST 7 : Modification d''une séance (changer la salle)
PROMPT =====================================================
BEGIN
  -- Modifier la séance 2 (TD1 INFO301) : changer salle A101 → B201
  PKG_SEANCES.pr_modifier_seance(
    p_id_seance => 2,
    p_id_salle  => 8   -- B201
  );
END;
/

-- ============================================================
-- TEST 8 : Affichage des vues
-- ============================================================
PROMPT =====================================================
PROMPT TEST 8 : Consultation des vues
PROMPT =====================================================

-- Planning groupe L2INFO-TD1
SELECT jour_semaine, heure_debut, heure_fin, type_seance, code_module, enseignant, code_salle
FROM   VW_PLANNING_COMPLET
WHERE  code_groupe = 'L2INFO-TD1'
ORDER  BY DECODE(jour_semaine,'LUNDI',1,'MARDI',2,'MERCREDI',3,'JEUDI',4,'VENDREDI',5,'SAMEDI',6);

-- Charge enseignants
SELECT matricule, enseignant, heures_planifiees, quota_horaire, taux_charge_pct
FROM   VW_CHARGE_ENSEIGNANTS
ORDER  BY taux_charge_pct DESC;

-- Journal d'audit
SELECT id_log, id_seance, action, utilisateur, date_action, detail
FROM   LOG_SEANCE
ORDER  BY date_action DESC;

PROMPT =====================================================
PROMPT Tous les tests terminés.
PROMPT =====================================================
