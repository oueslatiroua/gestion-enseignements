-- ============================================================
-- MINI-PROJET : Gestion des Enseignements Universitaires
-- Fichier 5 : Vues et Requêtes
-- ISSAT Sousse - AU 2025-2026
-- ============================================================

-- ============================================================
-- VUE 1 : Planning hebdomadaire complet (toutes séances)
-- ============================================================
CREATE OR REPLACE VIEW VW_PLANNING_COMPLET AS
SELECT
  s.id_seance,
  s.jour_semaine,
  s.heure_debut,
  s.heure_fin,
  s.type_seance,
  m.code_module,
  m.intitule          AS module_intitule,
  e.nom || ' ' || e.prenom AS enseignant,
  e.type_ens,
  sa.code_salle,
  sa.type_salle,
  sa.capacite         AS cap_salle,
  g.code_groupe,
  g.type_groupe,
  g.effectif          AS eff_groupe,
  n.nom_niveau,
  f.nom_filiere,
  s.semaine_debut,
  s.semaine_fin,
  s.periodicite
FROM   SEANCE     s
JOIN   MODULE     m  ON s.id_module     = m.id_module
JOIN   ENSEIGNANT e  ON s.id_enseignant = e.id_enseignant
JOIN   SALLE      sa ON s.id_salle      = sa.id_salle
JOIN   GROUPE     g  ON s.id_groupe     = g.id_groupe
JOIN   NIVEAU     n  ON g.id_niveau     = n.id_niveau
JOIN   FILIERE    f  ON n.id_filiere    = f.id_filiere;

-- ============================================================
-- VUE 2 : Charge horaire par enseignant
-- ============================================================
CREATE OR REPLACE VIEW VW_CHARGE_ENSEIGNANTS AS
SELECT
  e.id_enseignant,
  e.matricule,
  e.nom || ' ' || e.prenom AS enseignant,
  e.type_ens,
  e.quota_horaire,
  COUNT(s.id_seance)        AS nb_seances_planifiees,
  COUNT(s.id_seance) * 1.5  AS heures_planifiees,
  e.quota_horaire - COUNT(s.id_seance) * 1.5 AS heures_restantes,
  ROUND(COUNT(s.id_seance) * 1.5 / e.quota_horaire * 100, 1) AS taux_charge_pct
FROM   ENSEIGNANT e
LEFT   JOIN SEANCE s ON e.id_enseignant = s.id_enseignant
GROUP  BY e.id_enseignant, e.matricule, e.nom, e.prenom, e.type_ens, e.quota_horaire;

-- ============================================================
-- VUE 3 : Occupation des salles
-- ============================================================
CREATE OR REPLACE VIEW VW_OCCUPATION_SALLES AS
SELECT
  sa.id_salle,
  sa.code_salle,
  sa.nom_salle,
  sa.type_salle,
  sa.capacite,
  COUNT(s.id_seance)  AS nb_seances,
  -- Taux occupation : nb séances / (6 jours * créneaux disponibles) - estimation
  ROUND(COUNT(s.id_seance) / 30 * 100, 1) AS taux_occupation_pct
FROM   SALLE sa
LEFT   JOIN SEANCE s ON sa.id_salle = s.id_salle
GROUP  BY sa.id_salle, sa.code_salle, sa.nom_salle, sa.type_salle, sa.capacite;

-- ============================================================
-- VUE 4 : Modules avec volume horaire total
-- ============================================================
CREATE OR REPLACE VIEW VW_MODULES_DETAILS AS
SELECT
  m.id_module,
  m.code_module,
  m.intitule,
  m.coefficient,
  NVL(m.vol_cm,0) + NVL(m.vol_td,0) + NVL(m.vol_tp,0) AS vol_total,
  m.vol_cm, m.vol_td, m.vol_tp,
  sem.num_semestre,
  sem.annee_univ,
  n.nom_niveau,
  f.nom_filiere,
  COUNT(s.id_seance) AS nb_seances_planifiees
FROM   MODULE   m
JOIN   SEMESTRE sem ON m.id_semestre = sem.id_semestre
JOIN   NIVEAU   n   ON sem.id_niveau = n.id_niveau
JOIN   FILIERE  f   ON n.id_filiere  = f.id_filiere
LEFT   JOIN SEANCE s ON m.id_module  = s.id_module
GROUP  BY m.id_module, m.code_module, m.intitule, m.coefficient,
          m.vol_cm, m.vol_td, m.vol_tp,
          sem.num_semestre, sem.annee_univ, n.nom_niveau, f.nom_filiere;

-- ============================================================
-- REQUÊTES D'EXPLOITATION
-- ============================================================

-- Q1 : Planning hebdomadaire d'un groupe (ex : L2INFO-TD1)
-- ============================================================
PROMPT >> Q1 : Planning du groupe L2INFO-TD1
SELECT jour_semaine, heure_debut, heure_fin, type_seance,
       code_module, module_intitule, enseignant, code_salle
FROM   VW_PLANNING_COMPLET
WHERE  code_groupe = 'L2INFO-TD1'
ORDER  BY DECODE(jour_semaine,'LUNDI',1,'MARDI',2,'MERCREDI',3,'JEUDI',4,'VENDREDI',5,'SAMEDI',6),
          heure_debut;

-- Q2 : Planning hebdomadaire d'un enseignant
-- ============================================================
PROMPT >> Q2 : Planning de ENS001
SELECT jour_semaine, heure_debut, heure_fin, type_seance,
       code_module, module_intitule, code_groupe, code_salle
FROM   VW_PLANNING_COMPLET
WHERE  enseignant LIKE '%Ben Ali%'
ORDER  BY DECODE(jour_semaine,'LUNDI',1,'MARDI',2,'MERCREDI',3,'JEUDI',4,'VENDREDI',5,'SAMEDI',6),
          heure_debut;

-- Q3 : Occupation d'une salle
-- ============================================================
PROMPT >> Q3 : Occupation de AMPHI1
SELECT jour_semaine, heure_debut, heure_fin, type_seance,
       code_module, enseignant, code_groupe, eff_groupe
FROM   VW_PLANNING_COMPLET
WHERE  code_salle = 'AMPHI1'
ORDER  BY DECODE(jour_semaine,'LUNDI',1,'MARDI',2,'MERCREDI',3,'JEUDI',4,'VENDREDI',5,'SAMEDI',6),
          heure_debut;

-- Q4 : Salles libres pour un créneau donné
-- ============================================================
PROMPT >> Q4 : Salles libres LUNDI 08:00-09:30
SELECT sa.code_salle, sa.nom_salle, sa.type_salle, sa.capacite
FROM   SALLE sa
WHERE  fn_salle_libre(sa.id_salle, 'LUNDI', '08:00', '09:30') = 1
ORDER  BY sa.type_salle, sa.capacite;

-- Q5 : Charge horaire de tous les enseignants
-- ============================================================
PROMPT >> Q5 : Charge horaire enseignants
SELECT matricule, enseignant, type_ens,
       heures_planifiees, quota_horaire, taux_charge_pct || '%' AS taux
FROM   VW_CHARGE_ENSEIGNANTS
ORDER  BY taux_charge_pct DESC;

-- Q6 : Détection de conflits éventuels
-- ============================================================
PROMPT >> Q6 : Détection de conflits enseignant
SELECT a.id_seance AS seance1, b.id_seance AS seance2,
       a.id_enseignant, a.jour_semaine,
       a.heure_debut || '-' || a.heure_fin AS creneau_a,
       b.heure_debut || '-' || b.heure_fin AS creneau_b
FROM   SEANCE a, SEANCE b
WHERE  a.id_enseignant = b.id_enseignant
AND    a.id_seance     < b.id_seance
AND    a.jour_semaine  = b.jour_semaine
AND    NOT (a.heure_fin <= b.heure_debut OR b.heure_fin <= a.heure_debut);

-- Q7 : Liste des modules sans séance planifiée
-- ============================================================
PROMPT >> Q7 : Modules sans séance planifiée
SELECT m.code_module, m.intitule, n.nom_niveau, f.nom_filiere
FROM   MODULE   m
JOIN   SEMESTRE sem ON m.id_semestre = sem.id_semestre
JOIN   NIVEAU   n   ON sem.id_niveau = n.id_niveau
JOIN   FILIERE  f   ON n.id_filiere  = f.id_filiere
WHERE  NOT EXISTS (SELECT 1 FROM SEANCE s WHERE s.id_module = m.id_module);

-- Q8 : Statistiques par type de salle
-- ============================================================
PROMPT >> Q8 : Utilisation par type de salle
SELECT sa.type_salle,
       COUNT(DISTINCT sa.id_salle) AS nb_salles,
       COUNT(s.id_seance)          AS nb_seances_total,
       ROUND(AVG(sa.capacite))     AS capacite_moy
FROM   SALLE  sa
LEFT   JOIN SEANCE s ON sa.id_salle = s.id_salle
GROUP  BY sa.type_salle
ORDER  BY nb_seances_total DESC;

PROMPT >> Vues et requêtes créées avec succès.
