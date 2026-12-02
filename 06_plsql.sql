-- ============================================================
-- MINI-PROJET : Gestion des Enseignements Universitaires
-- Fichier 3 : Procédures et Fonctions PL/SQL - VERSION CORRIGÉE
-- ISSAT Sousse - AU 2025-2026
-- ============================================================

-- ============================================================
-- PACKAGE SPECIFICATION : PKG_SEANCES
-- ============================================================
CREATE OR REPLACE PACKAGE PKG_SEANCES AS

  FUNCTION fn_enseignant_disponible(
    p_id_ens    IN NUMBER,
    p_jour      IN VARCHAR2,
    p_hdeb      IN VARCHAR2,
    p_hfin      IN VARCHAR2,
    p_id_seance IN NUMBER DEFAULT NULL
  ) RETURN BOOLEAN;

  FUNCTION fn_salle_disponible(
    p_id_salle  IN NUMBER,
    p_jour      IN VARCHAR2,
    p_hdeb      IN VARCHAR2,
    p_hfin      IN VARCHAR2,
    p_id_seance IN NUMBER DEFAULT NULL
  ) RETURN BOOLEAN;

  FUNCTION fn_groupe_disponible(
    p_id_groupe IN NUMBER,
    p_jour      IN VARCHAR2,
    p_hdeb      IN VARCHAR2,
    p_hfin      IN VARCHAR2,
    p_id_seance IN NUMBER DEFAULT NULL
  ) RETURN BOOLEAN;

  FUNCTION fn_salle_compatible(
    p_id_salle    IN NUMBER,
    p_type_seance IN VARCHAR2
  ) RETURN BOOLEAN;

  PROCEDURE pr_ajouter_seance(
    p_id_module     IN NUMBER,
    p_id_enseignant IN NUMBER,
    p_id_salle      IN NUMBER,
    p_id_groupe     IN NUMBER,
    p_type_seance   IN VARCHAR2,
    p_jour          IN VARCHAR2,
    p_hdeb          IN VARCHAR2,
    p_hfin          IN VARCHAR2,
    p_sdeb          IN DATE,
    p_sfin          IN DATE,
    p_periodicite   IN VARCHAR2 DEFAULT 'HEBDOMADAIRE'
  );

  PROCEDURE pr_modifier_seance(
    p_id_seance     IN NUMBER,
    p_id_salle      IN NUMBER DEFAULT NULL,
    p_id_enseignant IN NUMBER DEFAULT NULL
  );

  PROCEDURE pr_supprimer_seance(p_id_seance IN NUMBER);

  PROCEDURE pr_charge_enseignant(p_id_enseignant IN NUMBER);

END PKG_SEANCES;
/

-- ============================================================
-- PACKAGE BODY : PKG_SEANCES
-- ============================================================
CREATE OR REPLACE PACKAGE BODY PKG_SEANCES AS

  -- ----------------------------------------------------------
  -- ? FN_CHEVAUCHEMENT : reste en PL/SQL pur (non appelée en SQL)
  -- Utilisée uniquement depuis PL/SQL pour lisibilité
  -- ----------------------------------------------------------
  FUNCTION fn_chevauchement(
    p_hdeb1 VARCHAR2, p_hfin1 VARCHAR2,
    p_hdeb2 VARCHAR2, p_hfin2 VARCHAR2
  ) RETURN BOOLEAN IS
  BEGIN
    RETURN NOT (p_hfin1 <= p_hdeb2 OR p_hfin2 <= p_hdeb1);
  END fn_chevauchement;

  -- ----------------------------------------------------------
  -- ? CORRIGÉ : fn_enseignant_disponible
  -- Remplacement de fn_chevauchement() dans le WHERE SQL
  -- par la logique inline : NOT (heure_fin <= p_hdeb OR p_hfin <= heure_debut)
  -- ----------------------------------------------------------
  FUNCTION fn_enseignant_disponible(
    p_id_ens    IN NUMBER,
    p_jour      IN VARCHAR2,
    p_hdeb      IN VARCHAR2,
    p_hfin      IN VARCHAR2,
    p_id_seance IN NUMBER DEFAULT NULL
  ) RETURN BOOLEAN IS
    v_count NUMBER;
  BEGIN
    SELECT COUNT(*) INTO v_count
    FROM   SEANCE
    WHERE  id_enseignant = p_id_ens
    AND    jour_semaine  = p_jour
    AND    NOT (heure_fin <= p_hdeb OR p_hfin <= heure_debut)  -- ? corrigé
    AND    (p_id_seance IS NULL OR id_seance <> p_id_seance);

    RETURN (v_count = 0);
  EXCEPTION
    WHEN OTHERS THEN RETURN FALSE;
  END fn_enseignant_disponible;

  -- ----------------------------------------------------------
  -- ? CORRIGÉ : fn_salle_disponible
  -- ----------------------------------------------------------
  FUNCTION fn_salle_disponible(
    p_id_salle  IN NUMBER,
    p_jour      IN VARCHAR2,
    p_hdeb      IN VARCHAR2,
    p_hfin      IN VARCHAR2,
    p_id_seance IN NUMBER DEFAULT NULL
  ) RETURN BOOLEAN IS
    v_count NUMBER;
  BEGIN
    SELECT COUNT(*) INTO v_count
    FROM   SEANCE
    WHERE  id_salle     = p_id_salle
    AND    jour_semaine = p_jour
    AND    NOT (heure_fin <= p_hdeb OR p_hfin <= heure_debut)  -- ? corrigé
    AND    (p_id_seance IS NULL OR id_seance <> p_id_seance);

    RETURN (v_count = 0);
  EXCEPTION
    WHEN OTHERS THEN RETURN FALSE;
  END fn_salle_disponible;

  -- ----------------------------------------------------------
  -- ? CORRIGÉ : fn_groupe_disponible
  -- ----------------------------------------------------------
  FUNCTION fn_groupe_disponible(
    p_id_groupe IN NUMBER,
    p_jour      IN VARCHAR2,
    p_hdeb      IN VARCHAR2,
    p_hfin      IN VARCHAR2,
    p_id_seance IN NUMBER DEFAULT NULL
  ) RETURN BOOLEAN IS
    v_count NUMBER;
  BEGIN
    SELECT COUNT(*) INTO v_count
    FROM   SEANCE
    WHERE  id_groupe    = p_id_groupe
    AND    jour_semaine = p_jour
    AND    NOT (heure_fin <= p_hdeb OR p_hfin <= heure_debut)  -- ? corrigé
    AND    (p_id_seance IS NULL OR id_seance <> p_id_seance);

    RETURN (v_count = 0);
  EXCEPTION
    WHEN OTHERS THEN RETURN FALSE;
  END fn_groupe_disponible;

  -- ----------------------------------------------------------
  -- fn_salle_compatible : inchangée (pas d'erreur)
  -- ----------------------------------------------------------
  FUNCTION fn_salle_compatible(
    p_id_salle    IN NUMBER,
    p_type_seance IN VARCHAR2
  ) RETURN BOOLEAN IS
    v_type_salle VARCHAR2(20);
  BEGIN
    SELECT type_salle INTO v_type_salle
    FROM   SALLE
    WHERE  id_salle = p_id_salle;

    IF p_type_seance = 'TP' THEN
      RETURN v_type_salle IN ('LABO_INFO','LABO_SCIENCE','SPECIALISEE');
    ELSIF p_type_seance = 'CM' THEN
      RETURN v_type_salle IN ('AMPHI','ORDINAIRE','SPECIALISEE');
    ELSE
      RETURN v_type_salle IN ('ORDINAIRE','SPECIALISEE','AMPHI');
    END IF;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN RETURN FALSE;
  END fn_salle_compatible;

  -- ----------------------------------------------------------
  -- pr_ajouter_seance : inchangée (appelle les fonctions PL/SQL,
  -- pas de SQL direct avec BOOLEAN)
  -- ----------------------------------------------------------
  PROCEDURE pr_ajouter_seance(
    p_id_module     IN NUMBER,
    p_id_enseignant IN NUMBER,
    p_id_salle      IN NUMBER,
    p_id_groupe     IN NUMBER,
    p_type_seance   IN VARCHAR2,
    p_jour          IN VARCHAR2,
    p_hdeb          IN VARCHAR2,
    p_hfin          IN VARCHAR2,
    p_sdeb          IN DATE,
    p_sfin          IN DATE,
    p_periodicite   IN VARCHAR2 DEFAULT 'HEBDOMADAIRE'
  ) IS
    v_cap_salle  NUMBER;
    v_eff_groupe NUMBER;
  BEGIN
    -- 1. Compatibilité salle/type
    IF NOT fn_salle_compatible(p_id_salle, p_type_seance) THEN
      RAISE_APPLICATION_ERROR(-20001,
        'ERREUR : La salle n''est pas compatible avec le type de séance ' || p_type_seance);
    END IF;

    -- 2. Capacité salle >= effectif groupe
    SELECT capacite INTO v_cap_salle  FROM SALLE  WHERE id_salle  = p_id_salle;
    SELECT effectif INTO v_eff_groupe FROM GROUPE WHERE id_groupe = p_id_groupe;

    IF v_cap_salle < v_eff_groupe THEN
      RAISE_APPLICATION_ERROR(-20002,
        'ERREUR : Capacité salle (' || v_cap_salle ||
        ') < effectif groupe (' || v_eff_groupe || ')');
    END IF;

    -- 3. Disponibilité enseignant
    IF NOT fn_enseignant_disponible(p_id_enseignant, p_jour, p_hdeb, p_hfin) THEN
      RAISE_APPLICATION_ERROR(-20003,
        'ERREUR : Conflit horaire enseignant id=' || p_id_enseignant ||
        ' le ' || p_jour || ' ' || p_hdeb || '-' || p_hfin);
    END IF;

    -- 4. Disponibilité salle
    IF NOT fn_salle_disponible(p_id_salle, p_jour, p_hdeb, p_hfin) THEN
      RAISE_APPLICATION_ERROR(-20004,
        'ERREUR : Salle id=' || p_id_salle ||
        ' déjà réservée le ' || p_jour || ' ' || p_hdeb || '-' || p_hfin);
    END IF;

    -- 5. Disponibilité groupe
    IF NOT fn_groupe_disponible(p_id_groupe, p_jour, p_hdeb, p_hfin) THEN
      RAISE_APPLICATION_ERROR(-20005,
        'ERREUR : Conflit de séance groupe id=' || p_id_groupe ||
        ' le ' || p_jour || ' ' || p_hdeb || '-' || p_hfin);
    END IF;

    -- Insertion
    INSERT INTO SEANCE (
      id_seance, id_module, id_enseignant, id_salle, id_groupe,
      type_seance, jour_semaine, heure_debut, heure_fin,
      semaine_debut, semaine_fin, periodicite
    ) VALUES (
      SEQ_SEANCE.NEXTVAL, p_id_module, p_id_enseignant, p_id_salle, p_id_groupe,
      p_type_seance, p_jour, p_hdeb, p_hfin, p_sdeb, p_sfin, p_periodicite
    );

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Séance ajoutée avec succès.');

  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      RAISE;
  END pr_ajouter_seance;

  -- ----------------------------------------------------------
  -- pr_modifier_seance : inchangée
  -- ----------------------------------------------------------
  PROCEDURE pr_modifier_seance(
    p_id_seance     IN NUMBER,
    p_id_salle      IN NUMBER DEFAULT NULL,
    p_id_enseignant IN NUMBER DEFAULT NULL
  ) IS
    v_jour SEANCE.jour_semaine%TYPE;
    v_hdeb SEANCE.heure_debut%TYPE;
    v_hfin SEANCE.heure_fin%TYPE;
    v_type SEANCE.type_seance%TYPE;
  BEGIN
    SELECT jour_semaine, heure_debut, heure_fin, type_seance
    INTO   v_jour, v_hdeb, v_hfin, v_type
    FROM   SEANCE
    WHERE  id_seance = p_id_seance;

    IF p_id_salle IS NOT NULL THEN
      IF NOT fn_salle_compatible(p_id_salle, v_type) THEN
        RAISE_APPLICATION_ERROR(-20011,
          'Nouvelle salle incompatible avec le type ' || v_type);
      END IF;
      IF NOT fn_salle_disponible(p_id_salle, v_jour, v_hdeb, v_hfin, p_id_seance) THEN
        RAISE_APPLICATION_ERROR(-20012,
          'Nouvelle salle déjà occupée sur ce créneau');
      END IF;
      UPDATE SEANCE SET id_salle = p_id_salle WHERE id_seance = p_id_seance;
      DBMS_OUTPUT.PUT_LINE('Salle modifiée avec succès.');
    END IF;

    IF p_id_enseignant IS NOT NULL THEN
      IF NOT fn_enseignant_disponible(
               p_id_enseignant, v_jour, v_hdeb, v_hfin, p_id_seance) THEN
        RAISE_APPLICATION_ERROR(-20013,
          'Nouvel enseignant déjà occupé sur ce créneau');
      END IF;
      UPDATE SEANCE SET id_enseignant = p_id_enseignant
      WHERE  id_seance = p_id_seance;
      DBMS_OUTPUT.PUT_LINE('Enseignant modifié avec succès.');
    END IF;

    COMMIT;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(-20010,
        'Séance id=' || p_id_seance || ' introuvable');
    WHEN OTHERS THEN
      ROLLBACK; RAISE;
  END pr_modifier_seance;

  -- ----------------------------------------------------------
  -- pr_supprimer_seance : inchangée
  -- ----------------------------------------------------------
  PROCEDURE pr_supprimer_seance(p_id_seance IN NUMBER) IS
    v_count NUMBER;
  BEGIN
    SELECT COUNT(*) INTO v_count
    FROM   SEANCE
    WHERE  id_seance = p_id_seance;

    IF v_count = 0 THEN
      RAISE_APPLICATION_ERROR(-20020,
        'Séance id=' || p_id_seance || ' introuvable');
    END IF;

    DELETE FROM SEANCE WHERE id_seance = p_id_seance;
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Séance ' || p_id_seance || ' supprimée.');
  END pr_supprimer_seance;

  -- ----------------------------------------------------------
  -- pr_charge_enseignant : inchangée
  -- ----------------------------------------------------------
  PROCEDURE pr_charge_enseignant(p_id_enseignant IN NUMBER) IS
    CURSOR cur_charge IS
      SELECT m.code_module, m.intitule, s.type_seance,
             COUNT(*)        AS nb_seances,
             COUNT(*) * 1.5  AS heures_estimees
      FROM   SEANCE s
      JOIN   MODULE m ON s.id_module = m.id_module
      WHERE  s.id_enseignant = p_id_enseignant
      GROUP BY m.code_module, m.intitule, s.type_seance
      ORDER BY m.code_module, s.type_seance;

    v_total_heures NUMBER := 0;
    v_ens_nom      VARCHAR2(160);
  BEGIN
    SELECT nom || ' ' || prenom INTO v_ens_nom
    FROM   ENSEIGNANT
    WHERE  id_enseignant = p_id_enseignant;

    DBMS_OUTPUT.PUT_LINE('=================================================');
    DBMS_OUTPUT.PUT_LINE('Charge horaire de : ' || v_ens_nom);
    DBMS_OUTPUT.PUT_LINE('=================================================');
    DBMS_OUTPUT.PUT_LINE(
      RPAD('Module',15) || RPAD('Intitulé',30) ||
      RPAD('Type',6)    || RPAD('Séances',8)   || 'Heures'
    );
    DBMS_OUTPUT.PUT_LINE(RPAD('-',70,'-'));

    FOR rec IN cur_charge LOOP
      v_total_heures := v_total_heures + rec.heures_estimees;
      DBMS_OUTPUT.PUT_LINE(
        RPAD(rec.code_module,15)             ||
        RPAD(SUBSTR(rec.intitule,1,29),30)   ||
        RPAD(rec.type_seance,6)              ||
        RPAD(rec.nb_seances,8)               ||
        rec.heures_estimees
      );
    END LOOP;

    DBMS_OUTPUT.PUT_LINE(RPAD('-',70,'-'));
    DBMS_OUTPUT.PUT_LINE('TOTAL HEURES PLANIFIÉES : ' || v_total_heures);
    DBMS_OUTPUT.PUT_LINE('=================================================');
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(-20030, 'Enseignant introuvable');
  END pr_charge_enseignant;

END PKG_SEANCES;
/

-- ============================================================
-- FONCTIONS AUTONOMES (inchangées, elles n'utilisaient pas
-- fn_chevauchement dans un contexte SQL)
-- ============================================================

CREATE OR REPLACE FUNCTION fn_volume_horaire_module(p_id_module IN NUMBER)
RETURN NUMBER IS
  v_vol NUMBER;
BEGIN
  SELECT (NVL(vol_cm,0) + NVL(vol_td,0) + NVL(vol_tp,0))
  INTO   v_vol
  FROM   MODULE
  WHERE  id_module = p_id_module;
  RETURN v_vol;
EXCEPTION
  WHEN NO_DATA_FOUND THEN RETURN 0;
END fn_volume_horaire_module;
/

CREATE OR REPLACE FUNCTION fn_seances_groupe_semaine(
  p_id_groupe  IN NUMBER,
  p_date_lundi IN DATE
) RETURN NUMBER IS
  v_count NUMBER;
BEGIN
  SELECT COUNT(*) INTO v_count
  FROM   SEANCE
  WHERE  id_groupe = p_id_groupe
  AND    p_date_lundi BETWEEN semaine_debut AND semaine_fin;
  RETURN v_count;
END fn_seances_groupe_semaine;
/

CREATE OR REPLACE FUNCTION fn_charge_horaire_enseignant(p_id_enseignant IN NUMBER)
RETURN NUMBER IS
  v_total NUMBER;
BEGIN
  SELECT COUNT(*) * 1.5 INTO v_total
  FROM   SEANCE
  WHERE  id_enseignant = p_id_enseignant;
  RETURN NVL(v_total, 0);
END fn_charge_horaire_enseignant;
/

CREATE OR REPLACE FUNCTION fn_salle_libre(
  p_id_salle IN NUMBER,
  p_jour     IN VARCHAR2,
  p_hdeb     IN VARCHAR2,
  p_hfin     IN VARCHAR2
) RETURN NUMBER IS
  v_count NUMBER;
BEGIN
  SELECT COUNT(*) INTO v_count
  FROM   SEANCE
  WHERE  id_salle     = p_id_salle
  AND    jour_semaine = p_jour
  AND    NOT (heure_fin <= p_hdeb OR p_hfin <= heure_debut);

  IF v_count = 0 THEN RETURN 1; ELSE RETURN 0; END IF;
END fn_salle_libre;
/

CREATE OR REPLACE FUNCTION fn_nb_modules_enseignant(p_id_enseignant IN NUMBER)
RETURN NUMBER IS
  v_count NUMBER;
BEGIN
  SELECT COUNT(DISTINCT id_module) INTO v_count
  FROM   SEANCE
  WHERE  id_enseignant = p_id_enseignant;
  RETURN NVL(v_count, 0);
END fn_nb_modules_enseignant;
/

PROMPT >> Package PKG_SEANCES et fonctions créés avec succès.