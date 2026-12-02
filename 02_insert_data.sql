-- ============================================================
-- MINI-PROJET : Gestion des Enseignements Universitaires
-- Fichier 2 : Données de test réalistes
-- ISSAT Sousse - AU 2025-2026
-- ============================================================

-- ============================================================
-- FILIÈRES
-- ============================================================
INSERT INTO FILIERE VALUES (SEQ_FILIERE.NEXTVAL, 'INFO', 'Informatique', 'Licence en ingénierie des systèmes informatiques');
INSERT INTO FILIERE VALUES (SEQ_FILIERE.NEXTVAL, 'MATH', 'Mathématiques Appliquées', 'Licence en mathématiques et statistiques');
INSERT INTO FILIERE VALUES (SEQ_FILIERE.NEXTVAL, 'GE', 'Génie Électrique', 'Licence en génie électrique et systèmes embarqués');
INSERT INTO FILIERE VALUES (SEQ_FILIERE.NEXTVAL, 'PREP', 'Cycle Préparatoire', 'Préparation aux cycles ingénieurs');

-- ============================================================
-- NIVEAUX
-- ============================================================
-- Informatique
INSERT INTO NIVEAU VALUES (SEQ_NIVEAU.NEXTVAL, 1, 'L1-INFO', 1);
INSERT INTO NIVEAU VALUES (SEQ_NIVEAU.NEXTVAL, 1, 'L2-INFO', 2);
INSERT INTO NIVEAU VALUES (SEQ_NIVEAU.NEXTVAL, 1, 'L3-INFO', 3);
-- Génie Électrique
INSERT INTO NIVEAU VALUES (SEQ_NIVEAU.NEXTVAL, 3, 'L1-GE', 1);
INSERT INTO NIVEAU VALUES (SEQ_NIVEAU.NEXTVAL, 3, 'L2-GE', 2);
-- Prépa
INSERT INTO NIVEAU VALUES (SEQ_NIVEAU.NEXTVAL, 4, 'PREP1', 1);

-- ============================================================
-- SEMESTRES
-- ============================================================
INSERT INTO SEMESTRE VALUES (SEQ_SEMESTRE.NEXTVAL, 1, 1, '2025-2026', TO_DATE('15/09/2025','DD/MM/YYYY'), TO_DATE('31/01/2026','DD/MM/YYYY'));
INSERT INTO SEMESTRE VALUES (SEQ_SEMESTRE.NEXTVAL, 1, 2, '2025-2026', TO_DATE('16/02/2026','DD/MM/YYYY'), TO_DATE('30/06/2026','DD/MM/YYYY'));
INSERT INTO SEMESTRE VALUES (SEQ_SEMESTRE.NEXTVAL, 2, 1, '2025-2026', TO_DATE('15/09/2025','DD/MM/YYYY'), TO_DATE('31/01/2026','DD/MM/YYYY'));
INSERT INTO SEMESTRE VALUES (SEQ_SEMESTRE.NEXTVAL, 2, 2, '2025-2026', TO_DATE('16/02/2026','DD/MM/YYYY'), TO_DATE('30/06/2026','DD/MM/YYYY'));
INSERT INTO SEMESTRE VALUES (SEQ_SEMESTRE.NEXTVAL, 3, 1, '2025-2026', TO_DATE('15/09/2025','DD/MM/YYYY'), TO_DATE('31/01/2026','DD/MM/YYYY'));
INSERT INTO SEMESTRE VALUES (SEQ_SEMESTRE.NEXTVAL, 3, 2, '2025-2026', TO_DATE('16/02/2026','DD/MM/YYYY'), TO_DATE('30/06/2026','DD/MM/YYYY'));

-- ============================================================
-- MODULES (L2-INFO, S3 = id_semestre 3)
-- ============================================================
INSERT INTO MODULE VALUES (SEQ_MODULE.NEXTVAL, 3, 'INFO301', 'Bases de Données',            3, 21, 21, 21);
INSERT INTO MODULE VALUES (SEQ_MODULE.NEXTVAL, 3, 'INFO302', 'Algorithmique Avancée',        3, 21, 21,  0);
INSERT INTO MODULE VALUES (SEQ_MODULE.NEXTVAL, 3, 'INFO303', 'Réseaux Informatiques',        2, 21, 21, 14);
INSERT INTO MODULE VALUES (SEQ_MODULE.NEXTVAL, 3, 'INFO304', 'Systèmes d''Exploitation',     3, 21, 21, 21);
INSERT INTO MODULE VALUES (SEQ_MODULE.NEXTVAL, 3, 'INFO305', 'Génie Logiciel',               2, 21, 21,  0);
-- L2-INFO S4
INSERT INTO MODULE VALUES (SEQ_MODULE.NEXTVAL, 4, 'INFO401', 'Programmation Web',            3, 21, 21, 21);
INSERT INTO MODULE VALUES (SEQ_MODULE.NEXTVAL, 4, 'INFO402', 'Intelligence Artificielle',    3, 21, 21,  0);
-- L3-INFO S5
INSERT INTO MODULE VALUES (SEQ_MODULE.NEXTVAL, 5, 'INFO501', 'Administration BD',            3, 14, 14, 14);
INSERT INTO MODULE VALUES (SEQ_MODULE.NEXTVAL, 5, 'INFO502', 'Architecture Logicielle',      3, 21, 21,  0);

-- ============================================================
-- ENSEIGNANTS
-- ============================================================
INSERT INTO ENSEIGNANT VALUES (SEQ_ENSEIGNANT.NEXTVAL,'ENS001','Ben Ali','Mohamed','m.benali@issat.tn','21000001','PERMANENT','Bases de Données',192);
INSERT INTO ENSEIGNANT VALUES (SEQ_ENSEIGNANT.NEXTVAL,'ENS002','Trabelsi','Sonia','s.trabelsi@issat.tn','21000002','PERMANENT','Algorithmique',192);
INSERT INTO ENSEIGNANT VALUES (SEQ_ENSEIGNANT.NEXTVAL,'ENS003','Haddad','Omar','o.haddad@issat.tn','21000003','PERMANENT','Réseaux',192);
INSERT INTO ENSEIGNANT VALUES (SEQ_ENSEIGNANT.NEXTVAL,'ENS004','Mansouri','Leila','l.mansouri@issat.tn','21000004','PERMANENT','Systèmes',192);
INSERT INTO ENSEIGNANT VALUES (SEQ_ENSEIGNANT.NEXTVAL,'ENS005','Gharbi','Karim',NULL,'21000005','VACATAIRE','Génie Logiciel',96);
INSERT INTO ENSEIGNANT VALUES (SEQ_ENSEIGNANT.NEXTVAL,'ENS006','Jouini','Rim','r.jouini@issat.tn','21000006','PERMANENT','Web / PHP',192);
INSERT INTO ENSEIGNANT VALUES (SEQ_ENSEIGNANT.NEXTVAL,'ENS007','Kharrat','Nabil',NULL,'21000007','VACATAIRE','IA / Machine Learning',96);

-- ============================================================
-- SALLES
-- ============================================================
INSERT INTO SALLE VALUES (SEQ_SALLE.NEXTVAL,'A101','Salle A101','ORDINAIRE',35,'Bâtiment A','Tableau, projecteur');
INSERT INTO SALLE VALUES (SEQ_SALLE.NEXTVAL,'A102','Salle A102','ORDINAIRE',35,'Bâtiment A','Tableau, projecteur');
INSERT INTO SALLE VALUES (SEQ_SALLE.NEXTVAL,'A103','Salle A103','ORDINAIRE',35,'Bâtiment A','Tableau');
INSERT INTO SALLE VALUES (SEQ_SALLE.NEXTVAL,'AMPHI1','Amphithéâtre 1','AMPHI',200,'Bâtiment Principal','Micro, vidéoprojecteur, gradins');
INSERT INTO SALLE VALUES (SEQ_SALLE.NEXTVAL,'AMPHI2','Amphithéâtre 2','AMPHI',150,'Bâtiment Principal','Micro, vidéoprojecteur, gradins');
INSERT INTO SALLE VALUES (SEQ_SALLE.NEXTVAL,'LINFO1','Laboratoire Informatique 1','LABO_INFO',30,'Bâtiment B','30 PCs, connexion réseau, vidéoprojecteur');
INSERT INTO SALLE VALUES (SEQ_SALLE.NEXTVAL,'LINFO2','Laboratoire Informatique 2','LABO_INFO',30,'Bâtiment B','30 PCs, connexion réseau');
INSERT INTO SALLE VALUES (SEQ_SALLE.NEXTVAL,'B201','Salle B201','ORDINAIRE',40,'Bâtiment B','Tableau, climatisation');

-- ============================================================
-- GROUPES (L2-INFO = id_niveau 2)
-- ============================================================
INSERT INTO GROUPE VALUES (SEQ_GROUPE.NEXTVAL, 2, 'L2INFO-CM', 'CM', 120);  -- promotion entière
INSERT INTO GROUPE VALUES (SEQ_GROUPE.NEXTVAL, 2, 'L2INFO-TD1','TD',  30);
INSERT INTO GROUPE VALUES (SEQ_GROUPE.NEXTVAL, 2, 'L2INFO-TD2','TD',  30);
INSERT INTO GROUPE VALUES (SEQ_GROUPE.NEXTVAL, 2, 'L2INFO-TD3','TD',  30);
INSERT INTO GROUPE VALUES (SEQ_GROUPE.NEXTVAL, 2, 'L2INFO-TD4','TD',  30);
INSERT INTO GROUPE VALUES (SEQ_GROUPE.NEXTVAL, 2, 'L2INFO-TP1','TP',  15);
INSERT INTO GROUPE VALUES (SEQ_GROUPE.NEXTVAL, 2, 'L2INFO-TP2','TP',  15);
INSERT INTO GROUPE VALUES (SEQ_GROUPE.NEXTVAL, 2, 'L2INFO-TP3','TP',  15);
INSERT INTO GROUPE VALUES (SEQ_GROUPE.NEXTVAL, 2, 'L2INFO-TP4','TP',  15);
-- L3-INFO
INSERT INTO GROUPE VALUES (SEQ_GROUPE.NEXTVAL, 3, 'L3INFO-CM', 'CM',  80);
INSERT INTO GROUPE VALUES (SEQ_GROUPE.NEXTVAL, 3, 'L3INFO-TD1','TD',  25);
INSERT INTO GROUPE VALUES (SEQ_GROUPE.NEXTVAL, 3, 'L3INFO-TP1','TP',  12);

-- ============================================================
-- QUELQUES ÉTUDIANTS (L2-INFO-TD1)
-- ============================================================
INSERT INTO ETUDIANT VALUES (SEQ_ETUDIANT.NEXTVAL, 2,'12345678','Ayari','Ahmed','a.ayari@etud.tn',TO_DATE('01/03/2005','DD/MM/YYYY'));
INSERT INTO ETUDIANT VALUES (SEQ_ETUDIANT.NEXTVAL, 2,'12345679','Ben Salah','Fatma','f.bensalah@etud.tn',TO_DATE('15/06/2004','DD/MM/YYYY'));
INSERT INTO ETUDIANT VALUES (SEQ_ETUDIANT.NEXTVAL, 2,'12345680','Chabbi','Youssef','y.chabbi@etud.tn',TO_DATE('22/11/2004','DD/MM/YYYY'));
INSERT INTO ETUDIANT VALUES (SEQ_ETUDIANT.NEXTVAL, 3,'12345681','Dridi','Mariem','m.dridi@etud.tn',TO_DATE('09/08/2004','DD/MM/YYYY'));
INSERT INTO ETUDIANT VALUES (SEQ_ETUDIANT.NEXTVAL, 3,'12345682','Elloumi','Sami','s.elloumi@etud.tn',TO_DATE('30/01/2005','DD/MM/YYYY'));

-- ============================================================
-- AFFECTATIONS MODULE
-- ============================================================
-- INFO301 Bases de Données
INSERT INTO AFFECTATION_MODULE VALUES (SEQ_AFFECTATION.NEXTVAL, 1, 1, 'CM','2025-2026');
INSERT INTO AFFECTATION_MODULE VALUES (SEQ_AFFECTATION.NEXTVAL, 1, 1, 'TD','2025-2026');
INSERT INTO AFFECTATION_MODULE VALUES (SEQ_AFFECTATION.NEXTVAL, 1, 1, 'TP','2025-2026');
-- INFO302 Algorithmique
INSERT INTO AFFECTATION_MODULE VALUES (SEQ_AFFECTATION.NEXTVAL, 2, 2, 'CM','2025-2026');
INSERT INTO AFFECTATION_MODULE VALUES (SEQ_AFFECTATION.NEXTVAL, 2, 2, 'TD','2025-2026');
-- INFO303 Réseaux
INSERT INTO AFFECTATION_MODULE VALUES (SEQ_AFFECTATION.NEXTVAL, 3, 3, 'CM','2025-2026');
INSERT INTO AFFECTATION_MODULE VALUES (SEQ_AFFECTATION.NEXTVAL, 3, 3, 'TD','2025-2026');
INSERT INTO AFFECTATION_MODULE VALUES (SEQ_AFFECTATION.NEXTVAL, 3, 3, 'TP','2025-2026');
-- INFO304 SE
INSERT INTO AFFECTATION_MODULE VALUES (SEQ_AFFECTATION.NEXTVAL, 4, 4, 'CM','2025-2026');
INSERT INTO AFFECTATION_MODULE VALUES (SEQ_AFFECTATION.NEXTVAL, 4, 4, 'TD','2025-2026');
-- INFO305 GL
INSERT INTO AFFECTATION_MODULE VALUES (SEQ_AFFECTATION.NEXTVAL, 5, 5, 'CM','2025-2026');

-- ============================================================
-- SÉANCES (planification réaliste)
-- Créneau format HH:MM – séances de 1h30
-- id_module, id_ens, id_salle, id_groupe, type, jour, hdeb, hfin, sdeb, sfin, period.
-- ============================================================

-- INFO301 CM - Lundi 08:00-09:30, Amphi1, groupe L2INFO-CM (id=1), enseignant ENS001 (id=1)
INSERT INTO SEANCE VALUES (SEQ_SEANCE.NEXTVAL, 1, 1, 4, 1, 'CM','LUNDI','08:00','09:30',
  TO_DATE('15/09/2025','DD/MM/YYYY'), TO_DATE('31/01/2026','DD/MM/YYYY'),'HEBDOMADAIRE');

-- INFO301 TD1 - Lundi 09:30-11:00, Salle A101, groupe L2INFO-TD1 (id=2)
INSERT INTO SEANCE VALUES (SEQ_SEANCE.NEXTVAL, 1, 1, 1, 2, 'TD','LUNDI','09:30','11:00',
  TO_DATE('15/09/2025','DD/MM/YYYY'), TO_DATE('31/01/2026','DD/MM/YYYY'),'HEBDOMADAIRE');

-- INFO301 TD2 - Lundi 11:00-12:30, Salle A102, groupe L2INFO-TD2 (id=3)
INSERT INTO SEANCE VALUES (SEQ_SEANCE.NEXTVAL, 1, 1, 2, 3, 'TD','LUNDI','11:00','12:30',
  TO_DATE('15/09/2025','DD/MM/YYYY'), TO_DATE('31/01/2026','DD/MM/YYYY'),'HEBDOMADAIRE');

-- INFO301 TP1 - Mardi 08:00-09:30, LINFO1, groupe L2INFO-TP1 (id=6)
INSERT INTO SEANCE VALUES (SEQ_SEANCE.NEXTVAL, 1, 1, 6, 6, 'TP','MARDI','08:00','09:30',
  TO_DATE('15/09/2025','DD/MM/YYYY'), TO_DATE('31/01/2026','DD/MM/YYYY'),'HEBDOMADAIRE');

-- INFO302 CM - Mardi 09:30-11:00, Amphi2, L2INFO-CM (id=1), ENS002 (id=2)
INSERT INTO SEANCE VALUES (SEQ_SEANCE.NEXTVAL, 2, 2, 5, 1, 'CM','MARDI','09:30','11:00',
  TO_DATE('15/09/2025','DD/MM/YYYY'), TO_DATE('31/01/2026','DD/MM/YYYY'),'HEBDOMADAIRE');

-- INFO302 TD1 - Mercredi 08:00-09:30, Salle A103, L2INFO-TD1 (id=2)
INSERT INTO SEANCE VALUES (SEQ_SEANCE.NEXTVAL, 2, 2, 3, 2, 'TD','MERCREDI','08:00','09:30',
  TO_DATE('15/09/2025','DD/MM/YYYY'), TO_DATE('31/01/2026','DD/MM/YYYY'),'HEBDOMADAIRE');

-- INFO303 CM - Jeudi 08:00-09:30, Amphi1, L2INFO-CM, ENS003 (id=3)
INSERT INTO SEANCE VALUES (SEQ_SEANCE.NEXTVAL, 3, 3, 4, 1, 'CM','JEUDI','08:00','09:30',
  TO_DATE('15/09/2025','DD/MM/YYYY'), TO_DATE('31/01/2026','DD/MM/YYYY'),'HEBDOMADAIRE');

-- INFO304 CM - Vendredi 08:00-09:30, Amphi2, L2INFO-CM, ENS004 (id=4)
INSERT INTO SEANCE VALUES (SEQ_SEANCE.NEXTVAL, 4, 4, 5, 1, 'CM','VENDREDI','08:00','09:30',
  TO_DATE('15/09/2025','DD/MM/YYYY'), TO_DATE('31/01/2026','DD/MM/YYYY'),'HEBDOMADAIRE');

-- INFO304 TD1 - Vendredi 09:30-11:00, Salle A101, L2INFO-TD1 (id=2)
INSERT INTO SEANCE VALUES (SEQ_SEANCE.NEXTVAL, 4, 4, 1, 2, 'TD','VENDREDI','09:30','11:00',
  TO_DATE('15/09/2025','DD/MM/YYYY'), TO_DATE('31/01/2026','DD/MM/YYYY'),'HEBDOMADAIRE');

-- INFO305 CM - Samedi 08:00-09:30, Amphi1, L2INFO-CM, ENS005 (id=5)
INSERT INTO SEANCE VALUES (SEQ_SEANCE.NEXTVAL, 5, 5, 4, 1, 'CM','SAMEDI','08:00','09:30',
  TO_DATE('15/09/2025','DD/MM/YYYY'), TO_DATE('31/01/2026','DD/MM/YYYY'),'HEBDOMADAIRE');

COMMIT;

PROMPT >> Données de test insérées avec succès.
