-- ============================================================
-- MINI-PROJET : Gestion des Enseignements Universitaires
-- Fichier 1 : Création des tables
-- ISSAT Sousse - AU 2025-2026
-- ============================================================

-- Suppression des tables (ordre inverse des dépendances)
BEGIN
  FOR t IN (
    SELECT table_name FROM user_tables
    WHERE table_name IN (
      'SEANCE','AFFECTATION_MODULE','GROUPE','ETUDIANT',
      'MODULE','SEMESTRE','NIVEAU','FILIERE',
      'ENSEIGNANT','SALLE'
    )
  ) LOOP
    EXECUTE IMMEDIATE 'DROP TABLE ' || t.table_name || ' CASCADE CONSTRAINTS';
  END LOOP;
END;
/

-- Suppression des séquences
BEGIN
  FOR s IN (
    SELECT sequence_name FROM user_sequences
    WHERE sequence_name IN (
      'SEQ_FILIERE','SEQ_NIVEAU','SEQ_SEMESTRE','SEQ_MODULE',
      'SEQ_ENSEIGNANT','SEQ_SALLE','SEQ_GROUPE','SEQ_ETUDIANT',
      'SEQ_SEANCE','SEQ_AFFECTATION'
    )
  ) LOOP
    EXECUTE IMMEDIATE 'DROP SEQUENCE ' || s.sequence_name;
  END LOOP;
END;
/

-- ============================================================
-- SÉQUENCES
-- ============================================================
CREATE SEQUENCE SEQ_FILIERE   START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE SEQ_NIVEAU    START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE SEQ_SEMESTRE  START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE SEQ_MODULE    START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE SEQ_ENSEIGNANT START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE SEQ_SALLE     START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE SEQ_GROUPE    START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE SEQ_ETUDIANT  START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE SEQ_SEANCE    START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE SEQ_AFFECTATION START WITH 1 INCREMENT BY 1 NOCACHE;

-- ============================================================
-- TABLE : FILIERE
-- ============================================================
CREATE TABLE FILIERE (
  id_filiere   NUMBER        PRIMARY KEY,
  code_filiere VARCHAR2(10)  NOT NULL UNIQUE,
  nom_filiere  VARCHAR2(100) NOT NULL,
  description  VARCHAR2(255)
);

-- ============================================================
-- TABLE : NIVEAU
-- ============================================================
CREATE TABLE NIVEAU (
  id_niveau   NUMBER       PRIMARY KEY,
  id_filiere  NUMBER       NOT NULL,
  nom_niveau  VARCHAR2(50) NOT NULL,  -- ex: L1, L2, L3
  annee       NUMBER(1)    NOT NULL CHECK (annee BETWEEN 1 AND 5),
  CONSTRAINT fk_niveau_filiere FOREIGN KEY (id_filiere) REFERENCES FILIERE(id_filiere),
  CONSTRAINT uq_niveau UNIQUE (id_filiere, nom_niveau)
);

-- ============================================================
-- TABLE : SEMESTRE
-- ============================================================
CREATE TABLE SEMESTRE (
  id_semestre   NUMBER       PRIMARY KEY,
  id_niveau     NUMBER       NOT NULL,
  num_semestre  NUMBER(1)    NOT NULL CHECK (num_semestre BETWEEN 1 AND 2),
  annee_univ    VARCHAR2(10) NOT NULL,  -- ex: 2025-2026
  date_debut    DATE,
  date_fin      DATE,
  CONSTRAINT fk_semestre_niveau FOREIGN KEY (id_niveau) REFERENCES NIVEAU(id_niveau),
  CONSTRAINT uq_semestre UNIQUE (id_niveau, num_semestre, annee_univ)
);

-- ============================================================
-- TABLE : MODULE
-- ============================================================
CREATE TABLE MODULE (
  id_module    NUMBER        PRIMARY KEY,
  id_semestre  NUMBER        NOT NULL,
  code_module  VARCHAR2(15)  NOT NULL UNIQUE,
  intitule     VARCHAR2(150) NOT NULL,
  coefficient  NUMBER(3,1)   NOT NULL CHECK (coefficient > 0),
  vol_cm       NUMBER(3)     DEFAULT 0 CHECK (vol_cm >= 0),   -- heures CM
  vol_td       NUMBER(3)     DEFAULT 0 CHECK (vol_td >= 0),   -- heures TD
  vol_tp       NUMBER(3)     DEFAULT 0 CHECK (vol_tp >= 0),   -- heures TP
  CONSTRAINT fk_module_semestre FOREIGN KEY (id_semestre) REFERENCES SEMESTRE(id_semestre)
);

-- ============================================================
-- TABLE : ENSEIGNANT
-- ============================================================
CREATE TABLE ENSEIGNANT (
  id_enseignant  NUMBER        PRIMARY KEY,
  matricule      VARCHAR2(20)  NOT NULL UNIQUE,
  nom            VARCHAR2(80)  NOT NULL,
  prenom         VARCHAR2(80)  NOT NULL,
  email          VARCHAR2(120) UNIQUE,
  telephone      VARCHAR2(20),
  type_ens       VARCHAR2(15)  NOT NULL CHECK (type_ens IN ('PERMANENT','VACATAIRE')),
  specialite     VARCHAR2(100),
  quota_horaire  NUMBER(3)     DEFAULT 192  -- heures max par an
);

-- ============================================================
-- TABLE : SALLE
-- ============================================================
CREATE TABLE SALLE (
  id_salle     NUMBER        PRIMARY KEY,
  code_salle   VARCHAR2(15)  NOT NULL UNIQUE,
  nom_salle    VARCHAR2(80)  NOT NULL,
  type_salle   VARCHAR2(20)  NOT NULL CHECK (type_salle IN ('ORDINAIRE','AMPHI','LABO_INFO','LABO_SCIENCE','SPECIALISEE')),
  capacite     NUMBER(4)     NOT NULL CHECK (capacite > 0),
  batiment     VARCHAR2(50),
  equipements  VARCHAR2(255)
);

-- ============================================================
-- TABLE : GROUPE
-- ============================================================
CREATE TABLE GROUPE (
  id_groupe    NUMBER       PRIMARY KEY,
  id_niveau    NUMBER       NOT NULL,
  code_groupe  VARCHAR2(15) NOT NULL UNIQUE,
  type_groupe  VARCHAR2(10) NOT NULL CHECK (type_groupe IN ('CM','TD','TP')),
  effectif     NUMBER(4)    NOT NULL CHECK (effectif > 0),
  CONSTRAINT fk_groupe_niveau FOREIGN KEY (id_niveau) REFERENCES NIVEAU(id_niveau)
);

-- ============================================================
-- TABLE : ETUDIANT (optionnelle, enrichissement)
-- ============================================================
CREATE TABLE ETUDIANT (
  id_etudiant  NUMBER        PRIMARY KEY,
  id_groupe    NUMBER        NOT NULL,
  cin          VARCHAR2(15)  UNIQUE,
  nom          VARCHAR2(80)  NOT NULL,
  prenom       VARCHAR2(80)  NOT NULL,
  email        VARCHAR2(120) UNIQUE,
  date_nais    DATE,
  CONSTRAINT fk_etudiant_groupe FOREIGN KEY (id_groupe) REFERENCES GROUPE(id_groupe)
);

-- ============================================================
-- TABLE : AFFECTATION_MODULE (enseignant affecté à un module)
-- ============================================================
CREATE TABLE AFFECTATION_MODULE (
  id_affectation  NUMBER      PRIMARY KEY,
  id_enseignant   NUMBER      NOT NULL,
  id_module       NUMBER      NOT NULL,
  type_seance     VARCHAR2(5) NOT NULL CHECK (type_seance IN ('CM','TD','TP')),
  annee_univ      VARCHAR2(10) NOT NULL,
  CONSTRAINT fk_aff_enseignant FOREIGN KEY (id_enseignant) REFERENCES ENSEIGNANT(id_enseignant),
  CONSTRAINT fk_aff_module     FOREIGN KEY (id_module)     REFERENCES MODULE(id_module),
  CONSTRAINT uq_affectation    UNIQUE (id_enseignant, id_module, type_seance, annee_univ)
);

-- ============================================================
-- TABLE : SEANCE
-- ============================================================
CREATE TABLE SEANCE (
  id_seance      NUMBER       PRIMARY KEY,
  id_module      NUMBER       NOT NULL,
  id_enseignant  NUMBER       NOT NULL,
  id_salle       NUMBER       NOT NULL,
  id_groupe      NUMBER       NOT NULL,
  type_seance    VARCHAR2(5)  NOT NULL CHECK (type_seance IN ('CM','TD','TP')),
  jour_semaine   VARCHAR2(10) NOT NULL CHECK (jour_semaine IN ('LUNDI','MARDI','MERCREDI','JEUDI','VENDREDI','SAMEDI')),
  heure_debut    VARCHAR2(5)  NOT NULL,  -- format HH:MM
  heure_fin      VARCHAR2(5)  NOT NULL,
  semaine_debut  DATE         NOT NULL,
  semaine_fin    DATE         NOT NULL,
  periodicite    VARCHAR2(15) DEFAULT 'HEBDOMADAIRE' CHECK (periodicite IN ('HEBDOMADAIRE','BIMENSUEL','EXCEPTIONNEL')),
  CONSTRAINT fk_seance_module     FOREIGN KEY (id_module)     REFERENCES MODULE(id_module),
  CONSTRAINT fk_seance_enseignant FOREIGN KEY (id_enseignant) REFERENCES ENSEIGNANT(id_enseignant),
  CONSTRAINT fk_seance_salle      FOREIGN KEY (id_salle)      REFERENCES SALLE(id_salle),
  CONSTRAINT fk_seance_groupe     FOREIGN KEY (id_groupe)     REFERENCES GROUPE(id_groupe),
  CONSTRAINT chk_heures           CHECK (heure_debut < heure_fin),
  CONSTRAINT chk_semaines         CHECK (semaine_debut <= semaine_fin)
);

-- Index utiles pour les requêtes fréquentes
CREATE INDEX idx_seance_enseignant ON SEANCE(id_enseignant, jour_semaine, heure_debut);
CREATE INDEX idx_seance_salle      ON SEANCE(id_salle, jour_semaine, heure_debut);
CREATE INDEX idx_seance_groupe     ON SEANCE(id_groupe, jour_semaine, heure_debut);
CREATE INDEX idx_seance_module     ON SEANCE(id_module);

COMMIT;

PROMPT >> Tables créées avec succès.
