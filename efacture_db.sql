CREATE DATABASE IF NOT EXISTS `efacture_db`
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE `efacture_db`;

SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS `remember_tokens`;
DROP TABLE IF EXISTS `paiements`;
DROP TABLE IF EXISTS `facture_lignes`;
DROP TABLE IF EXISTS `factures`;
DROP TABLE IF EXISTS `devis_lignes`;
DROP TABLE IF EXISTS `devis`;
DROP TABLE IF EXISTS `stock`;
DROP TABLE IF EXISTS `produits`;
DROP TABLE IF EXISTS `prospects`;
DROP TABLE IF EXISTS `responsables`;
DROP TABLE IF EXISTS `clients`;
DROP TABLE IF EXISTS `utilisateurs`;
-- Nettoyage éventuel des anciennes tables incompatibles
DROP TABLE IF EXISTS `facture_items`;
DROP TABLE IF EXISTS `devis_items`;
DROP TABLE IF EXISTS `contacts`;
DROP TABLE IF EXISTS `users`;

SET FOREIGN_KEY_CHECKS = 1;

-- ============================================================
-- STRUCTURE DES TABLES
-- ============================================================

-- 1. Utilisateurs
CREATE TABLE `utilisateurs` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `nom` VARCHAR(150) NOT NULL,
  `email` VARCHAR(191) NOT NULL,
  `password` VARCHAR(255) NOT NULL,
  `telephone` VARCHAR(50) DEFAULT NULL,
  `entreprise` VARCHAR(150) DEFAULT NULL,
  `adresse` TEXT DEFAULT NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_utilisateurs_email` (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 2. Jetons "Se souvenir de moi"
CREATE TABLE `remember_tokens` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id` INT UNSIGNED NOT NULL,
  `token` VARCHAR(255) NOT NULL,
  `expires_at` DATETIME NOT NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_remember_token` (`token`),
  KEY `idx_remember_user_id` (`user_id`),
  CONSTRAINT `fk_remember_tokens_user`
    FOREIGN KEY (`user_id`) REFERENCES `utilisateurs` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 3. Clients
CREATE TABLE `clients` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id` INT UNSIGNED NOT NULL,
  `nom` VARCHAR(150) NOT NULL,
  `telephone` VARCHAR(50) DEFAULT NULL,
  `email` VARCHAR(191) DEFAULT NULL,
  `adresse` TEXT DEFAULT NULL,
  `ice` VARCHAR(15) NOT NULL,
  `ville` VARCHAR(100) DEFAULT NULL,
  `code_postal` VARCHAR(20) DEFAULT NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_clients_user_id` (`user_id`),
  CONSTRAINT `fk_clients_user`
    FOREIGN KEY (`user_id`) REFERENCES `utilisateurs` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 4. Produits / Services
CREATE TABLE `produits` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id` INT UNSIGNED NOT NULL,
  `nom` VARCHAR(150) NOT NULL,
  `description` TEXT DEFAULT NULL,
  `prix` DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  `categorie` VARCHAR(100) DEFAULT NULL,
  `image_path` VARCHAR(255) DEFAULT '',
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_produits_user_id` (`user_id`),
  CONSTRAINT `fk_produits_user`
    FOREIGN KEY (`user_id`) REFERENCES `utilisateurs` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 5. Stock
CREATE TABLE `stock` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id` INT UNSIGNED NOT NULL,
  `produit_id` INT UNSIGNED NOT NULL,
  `quantite` INT NOT NULL DEFAULT 0,
  `seuil_alerte` INT NOT NULL DEFAULT 10,
  `emplacement` VARCHAR(150) DEFAULT '',
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_stock_user_produit` (`user_id`, `produit_id`),
  KEY `idx_stock_produit_id` (`produit_id`),
  CONSTRAINT `fk_stock_user`
    FOREIGN KEY (`user_id`) REFERENCES `utilisateurs` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_stock_produit`
    FOREIGN KEY (`produit_id`) REFERENCES `produits` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 6. Prospects
CREATE TABLE `prospects` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id` INT UNSIGNED NOT NULL,
  `nom` VARCHAR(150) NOT NULL,
  `entreprise` VARCHAR(150) DEFAULT NULL,
  `telephone` VARCHAR(50) DEFAULT NULL,
  `email` VARCHAR(191) DEFAULT NULL,
  `source` VARCHAR(100) DEFAULT NULL,
  `statut` ENUM('nouveau', 'contacte', 'suivi', 'converti') NOT NULL DEFAULT 'nouveau',
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_prospects_user_id` (`user_id`),
  CONSTRAINT `fk_prospects_user`
    FOREIGN KEY (`user_id`) REFERENCES `utilisateurs` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 7. Responsables
CREATE TABLE `responsables` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id` INT UNSIGNED NOT NULL,
  `nom` VARCHAR(150) NOT NULL,
  `email` VARCHAR(191) NOT NULL,
  `role` VARCHAR(100) NOT NULL,
  `permissions` TEXT DEFAULT NULL,
  `statut` ENUM('actif', 'inactif') NOT NULL DEFAULT 'actif',
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_responsables_user_email` (`user_id`, `email`),
  CONSTRAINT `fk_responsables_user`
    FOREIGN KEY (`user_id`) REFERENCES `utilisateurs` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 8. Devis
CREATE TABLE `devis` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id` INT UNSIGNED NOT NULL,
  `client_id` INT UNSIGNED NOT NULL,
  `numero_devis` VARCHAR(50) DEFAULT NULL,
  `date_creation` DATE NOT NULL,
  `date_validite` DATE NOT NULL,
  `statut` VARCHAR(30) NOT NULL DEFAULT 'en-cours',
  `taux_tva` DECIMAL(5,2) NOT NULL DEFAULT 20.00,
  `montant_ht` DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_devis_user_id` (`user_id`),
  KEY `idx_devis_client_id` (`client_id`),
  CONSTRAINT `fk_devis_user`
    FOREIGN KEY (`user_id`) REFERENCES `utilisateurs` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_devis_client`
    FOREIGN KEY (`client_id`) REFERENCES `clients` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 9. Lignes de devis
-- Note : produit_id sans FK stricte car le PHP envoie 0 pour une ligne libre sans produit
CREATE TABLE `devis_lignes` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `devis_id` INT UNSIGNED NOT NULL,
  `produit_id` INT UNSIGNED DEFAULT NULL,
  `description` VARCHAR(255) DEFAULT NULL,
  `quantite` DECIMAL(10,2) NOT NULL DEFAULT 1.00,
  `prix_unitaire` DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  PRIMARY KEY (`id`),
  KEY `idx_devis_lignes_devis_id` (`devis_id`),
  KEY `idx_devis_lignes_produit_id` (`produit_id`),
  CONSTRAINT `fk_devis_lignes_devis`
    FOREIGN KEY (`devis_id`) REFERENCES `devis` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 10. Factures
CREATE TABLE `factures` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id` INT UNSIGNED NOT NULL,
  `client_id` INT UNSIGNED NOT NULL,
  `numero_facture` VARCHAR(50) DEFAULT NULL,
  `date_facture` DATE NOT NULL,
  `date_echeance` DATE NOT NULL,
  `statut` ENUM('brouillon', 'envoyee', 'payee', 'impayee') NOT NULL DEFAULT 'brouillon',
  `taux_tva` DECIMAL(5,2) NOT NULL DEFAULT 20.00,
  `montant_ht` DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_factures_user_id` (`user_id`),
  KEY `idx_factures_client_id` (`client_id`),
  CONSTRAINT `fk_factures_user`
    FOREIGN KEY (`user_id`) REFERENCES `utilisateurs` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_factures_client`
    FOREIGN KEY (`client_id`) REFERENCES `clients` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 11. Lignes de facture
CREATE TABLE `facture_lignes` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `facture_id` INT UNSIGNED NOT NULL,
  `produit_id` INT UNSIGNED DEFAULT NULL,
  `description` VARCHAR(255) DEFAULT NULL,
  `quantite` DECIMAL(10,2) NOT NULL DEFAULT 1.00,
  `prix_unitaire` DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  PRIMARY KEY (`id`),
  KEY `idx_facture_lignes_facture_id` (`facture_id`),
  KEY `idx_facture_lignes_produit_id` (`produit_id`),
  CONSTRAINT `fk_facture_lignes_facture`
    FOREIGN KEY (`facture_id`) REFERENCES `factures` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 12. Paiements
CREATE TABLE `paiements` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id` INT UNSIGNED NOT NULL,
  `facture_id` INT UNSIGNED NOT NULL,
  `montant` DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  `mode_paiement` VARCHAR(50) NOT NULL DEFAULT 'virement',
  `date_paiement` DATE NOT NULL,
  `reference` VARCHAR(100) DEFAULT '',
  `notes` TEXT DEFAULT NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_paiements_user_id` (`user_id`),
  KEY `idx_paiements_facture_id` (`facture_id`),
  CONSTRAINT `fk_paiements_user`
    FOREIGN KEY (`user_id`) REFERENCES `utilisateurs` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_paiements_facture`
    FOREIGN KEY (`facture_id`) REFERENCES `factures` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- DONNÉES DE DÉMONSTRATION (compte : i.boutoucha1130@uca.ac.ma)
-- ============================================================

-- 1. Utilisateur principal (id = 1)
-- Remplacez 'password' par le hash généré avec password_hash() si votre login utilise password_verify()
INSERT INTO `utilisateurs` (`id`, `nom`, `email`, `password`, `telephone`, `entreprise`, `adresse`) VALUES
(1, 'Ismail Boutoucha', 'i.boutoucha1130@uca.ac.ma', 'password', '+212 6 12 34 56 78', 'Atlas Digital Solutions', '25 Avenue Mohammed V, Guéliz, Marrakech');

-- 2. Clients (10 sociétés marocaines)
INSERT INTO `clients` (`id`, `user_id`, `nom`, `telephone`, `email`, `adresse`, `ice`, `ville`, `code_postal`) VALUES
(1,  1, 'Tazi Négoce SARL - M. Youssef Tazi', '+212 5 22 45 67 89', 'contact@tazinegoce.ma', '42 Boulevard d''Anfa, Étage 3', '001548796000014', 'Casablanca', '20000'),
(2,  1, 'Berrada BTP & Travaux SA - M. Hassan Berrada', '+212 5 37 68 12 34', 'h.berrada@berradabtp.ma', '15 Avenue Allal Ben Abdellah, Agdal', '002365412000082', 'Rabat', '10020'),
(3,  1, 'Amrani Logistique SA - M. Rachid Amrani', '+212 5 39 34 55 10', 'direction@amranilogistique.ma', 'Zone Franche de Tanger, Lot 28', '001894523000057', 'Tanger', '90000'),
(4,  1, 'Chraibi Distribution SARL - M. Omar Chraibi', '+212 5 35 62 41 90', 'omar.chraibi@chraibidist.ma', '88 Avenue Hassan II, Ville Nouvelle', '002741859000031', 'Fès', '30000'),
(5,  1, 'Filali Médical Services SARL - M. Driss Filali', '+212 5 24 43 78 21', 'd.filali@filalimedical.ma', '112 Avenue Mohammed VI, Guéliz', '001632984000066', 'Marrakech', '40000'),
(6,  1, 'Alaoui Agro Export SARL - M. Mehdi Alaoui', '+212 5 28 84 19 65', 'mehdi@alaouiexport.ma', '24 Rue des Orangers, Talborjt', '002915634000048', 'Agadir', '80000'),
(7,  1, 'Oriental Élec SARL - M. Samir Bouazza', '+212 5 36 68 42 15', 's.bouazza@orientalelec.ma', '67 Boulevard Mohammed Derfoufi', '002481357000023', 'Oujda', '60000'),
(8,  1, 'Meknès Agri-Conseil SARL - M. Tariq Benmoussa', '+212 5 35 51 39 04', 't.benmoussa@meknesagri.ma', '19 Avenue des FAR, Hamria', '001973542000091', 'Meknès', '50000'),
(9,  1, 'Kénitra Auto Industrie SA - M. Khalid El Fassi', '+212 5 37 37 82 60', 'k.elfassi@kenitraauto.ma', 'Atlantic Free Zone, Lot 12', '003128465000019', 'Kénitra', '14000'),
(10, 1, 'Nord Habitat SARL - M. Anas El Khattabi', '+212 5 39 97 26 48', 'anas@nordhabitat.ma', '33 Avenue Mohammed V', '002659813000074', 'Tétouan', '93000');

-- 3. Produits / Services (12 articles)
INSERT INTO `produits` (`id`, `user_id`, `nom`, `description`, `prix`, `categorie`, `image_path`) VALUES
(1,  1, 'Développement site web vitrine', 'Conception responsive bilingue FR/AR avec optimisation SEO', 8500.00, 'Service', ''),
(2,  1, 'Plateforme e-commerce sur mesure', 'Boutique en ligne avec paiement CMI et suivi des commandes', 18500.00, 'Service', ''),
(3,  1, 'Hébergement cloud Maroc 1 an', 'Serveur SSD hébergé au Maroc, certificat SSL et sauvegardes', 2400.00, 'Service', ''),
(4,  1, 'Module ERP facturation & stock', 'Solution complète de gestion commerciale et e-facturation', 22000.00, 'Logiciel', ''),
(5,  1, 'Licence logiciel comptable Pro', 'Abonnement annuel conforme au plan comptable marocain (3 postes)', 3600.00, 'Logiciel', ''),
(6,  1, 'Serveur Dell PowerEdge T150', 'Serveur tour Intel Xeon, 32 Go RAM, 2x 1 To SSD', 14500.00, 'Matériel', ''),
(7,  1, 'Onduleur APC Smart-UPS 1500VA', 'Protection électrique pour serveur et baie réseau', 4200.00, 'Matériel', ''),
(8,  1, 'Terminal point de vente tactile', 'Pack caisse tactile avec imprimante thermique et tiroir-caisse', 6800.00, 'Matériel', ''),
(9,  1, 'Audit cybersécurité & loi 09-08', 'Diagnostic sécurité et conformité CNDP avec plan d''action', 12000.00, 'Consultation', ''),
(10, 1, 'Formation équipe e-facturation', 'Session pratique sur site d''une journée (max 10 participants)', 3500.00, 'Formation', ''),
(11, 1, 'Contrat maintenance annuelle IT', 'Support préventif et curatif 5j/7, intervention sous 4h', 6000.00, 'Maintenance', ''),
(12, 1, 'Forfait déplacement & installation', 'Mise en service sur site, câblage et paramétrage initial', 1800.00, 'Autre', '');

-- 4. Stock (10 entrées : normal, alerte basse et rupture)
INSERT INTO `stock` (`user_id`, `produit_id`, `quantite`, `seuil_alerte`, `emplacement`) VALUES
(1, 3,  36, 10, 'Datacenter Rabat - Rack C1'),
(1, 4,  12, 3,  'Dépôt licences ERP'),
(1, 5,  25, 10, 'Licences numériques'),
(1, 6,  10, 4,  'Entrepôt Ain Sebaa - Allée A1'),
(1, 7,  3,  5,  'Entrepôt Ain Sebaa - Allée A2'),
(1, 8,  0,  4,  'Entrepôt Ain Sebaa - Allée B1'),
(1, 9,  7,  2,  'Capacité mensuelle consultants'),
(1, 10, 4,  5,  'Planning formateurs'),
(1, 11, 16, 5,  'Contrats SLA disponibles'),
(1, 12, 14, 3,  'Équipe intervention terrain');

-- 5. Prospects (8 contacts)
INSERT INTO `prospects` (`user_id`, `nom`, `entreprise`, `telephone`, `email`, `source`, `statut`) VALUES
(1, 'Karim Benjelloun', 'Atlas Logistique SARL', '+212 6 61 24 88 10', 'k.benjelloun@atlaslog.ma', 'site_web', 'nouveau'),
(1, 'Nabil El Mansouri', 'Rif Conseil & Audit', '+212 6 62 45 31 09', 'n.elmansouri@rifconseil.ma', 'recommandation', 'contacte'),
(1, 'Soufiane Radi', 'Souss Distribution SARL', '+212 6 64 78 52 13', 's.radi@soussdist.ma', 'reseaux_sociaux', 'suivi'),
(1, 'Hicham Idrissi', 'Oujda Tech Services', '+212 6 65 90 14 77', 'h.idrissi@oujdatech.ma', 'salon', 'contacte'),
(1, 'Adil Lahlou', 'Fès Textile Export SA', '+212 6 66 33 49 28', 'a.lahlou@festextile.ma', 'telephone', 'suivi'),
(1, 'Mustapha Kettani', 'Tanger Maritime Services', '+212 6 67 12 65 84', 'm.kettani@tangermaritime.ma', 'site_web', 'nouveau'),
(1, 'Yassine Cherkaoui', 'Tadla Agro SARL', '+212 6 68 57 90 36', 'y.cherkaoui@tadlaagro.ma', 'recommandation', 'converti'),
(1, 'Hamza Bennis', 'Kénitra Plastique SA', '+212 6 69 41 23 55', 'h.bennis@kenitraplast.ma', 'salon', 'converti');

-- 6. Responsables (4 collaborateurs)
INSERT INTO `responsables` (`user_id`, `nom`, `email`, `role`, `permissions`, `statut`) VALUES
(1, 'Amine El Idrissi', 'a.elidrissi@monentreprise.ma', 'Comptable', '["factures","paiements","rapports"]', 'actif'),
(1, 'Marouane Benali', 'm.benali@monentreprise.ma', 'Commercial', '["devis","clients","prospects","produits"]', 'actif'),
(1, 'Reda Tahiri', 'r.tahiri@monentreprise.ma', 'Gestionnaire Stock', '["produits","stock"]', 'actif'),
(1, 'Walid El Hachimi', 'w.elhachimi@monentreprise.ma', 'Assistant Facturation', '["clients","devis","factures"]', 'inactif');

-- 7. Devis (8 devis, juillet à décembre 2026)
INSERT INTO `devis` (`id`, `user_id`, `client_id`, `numero_devis`, `date_creation`, `date_validite`, `statut`, `taux_tva`, `montant_ht`) VALUES
(1, 1, 3,  'DEV-2026-001', '2026-07-10', '2026-08-09', 'accepte',  20.00, 18700.00),
(2, 1, 5,  'DEV-2026-002', '2026-08-14', '2026-09-13', 'refuse',   20.00, 29000.00),
(3, 1, 7,  'DEV-2026-003', '2026-09-04', '2026-10-04', 'accepte',  20.00, 10900.00),
(4, 1, 9,  'DEV-2026-004', '2026-10-08', '2026-11-07', 'accepte',  20.00, 28000.00),
(5, 1, 2,  'DEV-2026-005', '2026-11-03', '2026-12-03', 'accepte',  20.00, 20900.00),
(6, 1, 6,  'DEV-2026-006', '2026-11-28', '2026-12-28', 'en-cours', 20.00, 17100.00),
(7, 1, 8,  'DEV-2026-007', '2026-12-10', '2027-01-09', 'en-cours', 20.00, 19200.00),
(8, 1, 10, 'DEV-2026-008', '2026-12-19', '2027-01-18', 'en-cours', 20.00, 16900.00);

INSERT INTO `devis_lignes` (`devis_id`, `produit_id`, `description`, `quantite`, `prix_unitaire`) VALUES
(1, 6,  'Serveur Dell PowerEdge T150', 1.00, 14500.00),
(1, 7,  'Onduleur APC Smart-UPS 1500VA', 1.00, 4200.00),
(2, 4,  'Module ERP facturation & stock', 1.00, 22000.00),
(2, 10, 'Formation équipe e-facturation', 2.00, 3500.00),
(3, 1,  'Développement site web vitrine', 1.00, 8500.00),
(3, 3,  'Hébergement cloud Maroc 1 an', 1.00, 2400.00),
(4, 4,  'Module ERP facturation & stock', 1.00, 22000.00),
(4, 11, 'Contrat maintenance annuelle IT', 1.00, 6000.00),
(5, 2,  'Plateforme e-commerce sur mesure', 1.00, 18500.00),
(5, 3,  'Hébergement cloud Maroc 1 an', 1.00, 2400.00),
(6, 8,  'Terminal point de vente tactile', 2.00, 6800.00),
(6, 10, 'Formation équipe e-facturation', 1.00, 3500.00),
(7, 9,  'Audit cybersécurité & loi 09-08', 1.00, 12000.00),
(7, 5,  'Licence logiciel comptable Pro', 2.00, 3600.00),
(8, 1,  'Développement site web vitrine', 1.00, 8500.00),
(8, 11, 'Contrat maintenance annuelle IT', 1.00, 6000.00),
(8, 3,  'Hébergement cloud Maroc 1 an', 1.00, 2400.00);

-- 8. Factures (14 factures, juillet à décembre 2026)
INSERT INTO `factures` (`id`, `user_id`, `client_id`, `numero_facture`, `date_facture`, `date_echeance`, `statut`, `taux_tva`, `montant_ht`) VALUES
(1,  1, 1,  'FAC-2026-001', '2026-07-06', '2026-08-05', 'payee',     20.00, 10700.00),
(2,  1, 3,  'FAC-2026-002', '2026-07-22', '2026-08-21', 'payee',     20.00, 18700.00),
(3,  1, 6,  'FAC-2026-003', '2026-08-09', '2026-09-08', 'payee',     20.00, 12700.00),
(4,  1, 4,  'FAC-2026-004', '2026-08-25', '2026-09-24', 'payee',     20.00, 15400.00),
(5,  1, 7,  'FAC-2026-005', '2026-09-12', '2026-10-12', 'payee',     20.00, 10900.00),
(6,  1, 8,  'FAC-2026-006', '2026-09-27', '2026-10-27', 'payee',     20.00, 13200.00),
(7,  1, 9,  'FAC-2026-007', '2026-10-14', '2026-11-13', 'payee',     20.00, 28000.00),
(8,  1, 10, 'FAC-2026-008', '2026-10-28', '2026-11-27', 'impayee',   20.00, 18700.00),
(9,  1, 2,  'FAC-2026-009', '2026-11-08', '2026-12-08', 'payee',     20.00, 20900.00),
(10, 1, 1,  'FAC-2026-010', '2026-11-18', '2026-12-18', 'impayee',   20.00, 10300.00),
(11, 1, 5,  'FAC-2026-011', '2026-12-02', '2027-01-01', 'payee',     20.00, 15600.00),
(12, 1, 4,  'FAC-2026-012', '2026-12-09', '2027-01-08', 'envoyee',   20.00, 12000.00),
(13, 1, 3,  'FAC-2026-013', '2026-12-15', '2027-01-14', 'envoyee',   20.00, 10200.00),
(14, 1, 9,  'FAC-2026-014', '2026-12-21', '2027-01-20', 'brouillon', 20.00, 10800.00);

INSERT INTO `facture_lignes` (`facture_id`, `produit_id`, `description`, `quantite`, `prix_unitaire`) VALUES
(1,  5,  'Licence logiciel comptable Pro', 2.00, 3600.00),
(1,  10, 'Formation équipe e-facturation', 1.00, 3500.00),
(2,  6,  'Serveur Dell PowerEdge T150', 1.00, 14500.00),
(2,  7,  'Onduleur APC Smart-UPS 1500VA', 1.00, 4200.00),
(3,  1,  'Développement site web vitrine', 1.00, 8500.00),
(3,  3,  'Hébergement cloud Maroc 1 an', 1.00, 2400.00),
(3,  12, 'Forfait déplacement & installation', 1.00, 1800.00),
(4,  8,  'Terminal point de vente tactile', 2.00, 6800.00),
(4,  12, 'Forfait déplacement & installation', 1.00, 1800.00),
(5,  1,  'Développement site web vitrine', 1.00, 8500.00),
(5,  3,  'Hébergement cloud Maroc 1 an', 1.00, 2400.00),
(6,  11, 'Contrat maintenance annuelle IT', 1.00, 6000.00),
(6,  5,  'Licence logiciel comptable Pro', 2.00, 3600.00),
(7,  4,  'Module ERP facturation & stock', 1.00, 22000.00),
(7,  11, 'Contrat maintenance annuelle IT', 1.00, 6000.00),
(8,  6,  'Serveur Dell PowerEdge T150', 1.00, 14500.00),
(8,  7,  'Onduleur APC Smart-UPS 1500VA', 1.00, 4200.00),
(9,  2,  'Plateforme e-commerce sur mesure', 1.00, 18500.00),
(9,  3,  'Hébergement cloud Maroc 1 an', 1.00, 2400.00),
(10, 8,  'Terminal point de vente tactile', 1.00, 6800.00),
(10, 10, 'Formation équipe e-facturation', 1.00, 3500.00),
(11, 9,  'Audit cybersécurité & loi 09-08', 1.00, 12000.00),
(11, 5,  'Licence logiciel comptable Pro', 1.00, 3600.00),
(12, 1,  'Développement site web vitrine', 1.00, 8500.00),
(12, 10, 'Formation équipe e-facturation', 1.00, 3500.00),
(13, 7,  'Onduleur APC Smart-UPS 1500VA', 2.00, 4200.00),
(13, 12, 'Forfait déplacement & installation', 1.00, 1800.00),
(14, 3,  'Hébergement cloud Maroc 1 an', 2.00, 2400.00),
(14, 11, 'Contrat maintenance annuelle IT', 1.00, 6000.00);

-- 9. Paiements (12 règlements répartis de juillet à décembre 2026)
INSERT INTO `paiements` (`user_id`, `facture_id`, `montant`, `mode_paiement`, `date_paiement`, `reference`, `notes`) VALUES
(1, 1,  12840.00, 'cheque',   '2026-07-18', 'CHQ-BCP-612480',    'Chèque Banque Populaire Casablanca encaissé'),
(1, 2,  22440.00, 'virement', '2026-08-03', 'VIR-BOA-2026-0412', 'Virement Bank of Africa Tanger'),
(1, 3,  15240.00, 'especes',  '2026-08-21', 'ESP-AGA-2026-009',  'Règlement espèces contre reçu signé'),
(1, 4,  18480.00, 'carte',    '2026-09-04', 'CMI-TX-612845',     'Paiement en ligne par carte via CMI'),
(1, 5,  13080.00, 'virement', '2026-09-23', 'VIR-AWB-2026-0518', 'Virement Attijariwafa Bank Oujda'),
(1, 6,  15840.00, 'cheque',   '2026-10-10', 'CHQ-BMCI-748105',   'Chèque BMCI Meknès encaissé'),
(1, 7,  16800.00, 'virement', '2026-10-20', 'VIR-CDM-2026-0691', 'Acompte 50% à la signature ERP'),
(1, 7,  16800.00, 'virement', '2026-11-05', 'VIR-CDM-2026-0738', 'Solde 50% à la mise en production'),
(1, 8,  8000.00,  'especes',  '2026-11-16', 'ESP-TET-2026-019',  'Acompte partiel, solde en retard'),
(1, 9,  25080.00, 'virement', '2026-11-24', 'VIR-AWB-2026-0812', 'Virement intégral Rabat'),
(1, 11, 18720.00, 'virement', '2026-12-11', 'VIR-CIH-2026-0945', 'Virement CIH Bank Marrakech'),
(1, 12, 5000.00,  'carte',    '2026-12-18', 'CMI-TX-994218',     'Avance réglée en ligne via CMI');