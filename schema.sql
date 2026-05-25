-- ============================================================
-- PROJET FINAL : Segmentation client e-commerce (RFM)
-- MSc2 Manager Data Marketing - INSEEC 2026
-- ============================================================

-- Création de la base
DROP DATABASE IF EXISTS ecommerce_rfm;
CREATE DATABASE ecommerce_rfm CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE ecommerce_rfm;

-- ============================================================
-- PARTIE 1 : CREATION DES TABLES
-- ============================================================

CREATE TABLE categories (
    id_categorie INT PRIMARY KEY AUTO_INCREMENT,
    nom_categorie VARCHAR(100) NOT NULL
);

CREATE TABLE clients (
    id_client INT PRIMARY KEY AUTO_INCREMENT,
    nom VARCHAR(100) NOT NULL,
    email VARCHAR(150) UNIQUE,
    pays VARCHAR(50) NOT NULL,
    date_inscription DATE NOT NULL
);

CREATE TABLE produits (
    id_produit INT PRIMARY KEY AUTO_INCREMENT,
    nom_produit VARCHAR(200) NOT NULL,
    prix_unitaire DECIMAL(10,2) NOT NULL,
    id_categorie INT NOT NULL,
    FOREIGN KEY (id_categorie) REFERENCES categories(id_categorie)
);

CREATE TABLE commandes (
    id_commande INT PRIMARY KEY AUTO_INCREMENT,
    id_client INT NOT NULL,
    date_commande DATE NOT NULL,
    statut VARCHAR(20) NOT NULL DEFAULT 'livree',
    FOREIGN KEY (id_client) REFERENCES clients(id_client)
);

-- Table de jonction : relation MANY-TO-MANY entre commandes et produits
CREATE TABLE lignes_commande (
    id_ligne INT PRIMARY KEY AUTO_INCREMENT,
    id_commande INT NOT NULL,
    id_produit INT NOT NULL,
    quantite INT NOT NULL,
    prix_total DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (id_commande) REFERENCES commandes(id_commande),
    FOREIGN KEY (id_produit) REFERENCES produits(id_produit)
);

-- ============================================================
-- PARTIE 2 : INSERTION DES DONNEES
-- ============================================================

-- Categories (5)
INSERT INTO categories (nom_categorie) VALUES
('Électronique'), ('Mode'), ('Maison & Déco'), ('Sport'), ('Beauté');

-- Clients (50)
INSERT INTO clients (nom, email, pays, date_inscription) VALUES
('Alice Martin', 'alice.martin@email.com', 'France', '2023-01-15'),
('Bob Dupont', 'bob.dupont@email.com', 'France', '2023-02-20'),
('Clara Leroy', 'clara.leroy@email.com', 'Belgique', '2023-03-10'),
('David Moreau', 'david.moreau@email.com', 'France', '2023-04-05'),
('Emma Bernard', 'emma.bernard@email.com', 'Suisse', '2023-05-12'),
('François Petit', 'francois.petit@email.com', 'France', '2023-06-01'),
('Gabrielle Roux', 'gabrielle.roux@email.com', 'France', '2023-06-15'),
('Hugo Lambert', 'hugo.lambert@email.com', 'Belgique', '2023-07-20'),
('Isabelle Faure', 'isabelle.faure@email.com', 'France', '2023-08-03'),
('Jules Garcia', 'jules.garcia@email.com', 'France', '2023-08-25'),
('Karine Dubois', 'karine.dubois@email.com', 'Suisse', '2023-09-10'),
('Léo Thomas', 'leo.thomas@email.com', 'France', '2023-09-28'),
('Marie Robert', 'marie.robert@email.com', 'France', '2023-10-05'),
('Nathan Richard', 'nathan.richard@email.com', 'Belgique', '2023-10-20'),
('Olivia Simon', 'olivia.simon@email.com', 'France', '2023-11-01'),
('Pierre Laurent', 'pierre.laurent@email.com', 'France', '2023-11-15'),
('Quentin Michel', 'quentin.michel@email.com', 'Suisse', '2023-12-01'),
('Rose Lefevre', 'rose.lefevre@email.com', 'France', '2023-12-10'),
('Sébastien Morel', 'sebastien.morel@email.com', 'France', '2024-01-05'),
('Tania Fournier', 'tania.fournier@email.com', 'Belgique', '2024-01-18'),
('Ugo Girard', 'ugo.girard@email.com', 'France', '2024-02-01'),
('Valérie Andre', 'valerie.andre@email.com', 'France', '2024-02-14'),
('William Mercier', 'william.mercier@email.com', 'Suisse', '2024-03-01'),
('Xénia Duval', 'xenia.duval@email.com', 'France', '2024-03-10'),
('Yann Bonnet', 'yann.bonnet@email.com', 'France', '2024-04-05'),
('Zoé Blanc', 'zoe.blanc@email.com', 'Belgique', '2024-04-20'),
('Antoine Chevalier', 'antoine.chevalier@email.com', 'France', '2024-05-01'),
('Brigitte Perrin', 'brigitte.perrin@email.com', 'France', '2024-05-15'),
('Clément Muller', 'clement.muller@email.com', 'Suisse', '2024-06-01'),
('Diane Robin', 'diane.robin@email.com', 'France', '2024-06-12'),
('Étienne Masson', 'etienne.masson@email.com', 'France', '2024-07-01'),
('Fanny Fontaine', 'fanny.fontaine@email.com', 'Belgique', '2024-07-15'),
('Guillaume Rousseau', 'guillaume.rousseau@email.com', 'France', '2024-08-01'),
('Hélène Vincent', 'helene.vincent@email.com', 'France', '2024-08-20'),
('Igor Noel', 'igor.noel@email.com', 'Suisse', '2024-09-01'),
('Julie Henry', 'julie.henry@email.com', 'France', '2024-09-15'),
('Kevin Roussel', 'kevin.roussel@email.com', 'France', '2024-10-01'),
('Laura Mathieu', 'laura.mathieu@email.com', 'Belgique', '2024-10-12'),
('Maxime Clement', 'maxime.clement@email.com', 'France', '2024-11-01'),
('Nadia Gauthier', 'nadia.gauthier@email.com', 'France', '2024-11-15'),
('Oscar Dumont', 'oscar.dumont@email.com', 'Suisse', '2024-12-01'),
('Pauline Lemaire', 'pauline.lemaire@email.com', 'France', '2024-12-10'),
('Rémi David', 'remi.david@email.com', 'France', '2025-01-05'),
('Sophie Bertrand', 'sophie.bertrand@email.com', 'Belgique', '2025-01-20'),
('Théo Morin', 'theo.morin@email.com', 'France', '2025-02-01'),
('Ursula Guerin', 'ursula.guerin@email.com', 'France', '2025-02-14'),
('Victor Picard', 'victor.picard@email.com', 'Suisse', '2025-03-01'),
('Wendy Sanchez', 'wendy.sanchez@email.com', 'France', '2025-03-10'),
('Xavier Ferreira', 'xavier.ferreira@email.com', 'France', '2025-04-01'),
('Yasmine Colin', 'yasmine.colin@email.com', 'Belgique', '2025-04-15');

-- Produits (30)
INSERT INTO produits (nom_produit, prix_unitaire, id_categorie) VALUES
('Smartphone Galaxy S24', 899.99, 1),
('Casque Bluetooth Sony', 149.99, 1),
('Tablette iPad Air', 699.99, 1),
('Enceinte JBL Flip', 89.99, 1),
('Montre connectée Garmin', 299.99, 1),
('Clavier mécanique Logitech', 129.99, 1),
('T-shirt coton bio', 29.99, 2),
('Jean slim noir', 59.99, 2),
('Baskets Nike Air Max', 139.99, 2),
('Veste en cuir', 199.99, 2),
('Robe été fleurie', 49.99, 2),
('Pull cachemire', 89.99, 2),
('Lampe design LED', 79.99, 3),
('Coussin velours', 24.99, 3),
('Tapis berbère', 149.99, 3),
('Bougie parfumée', 19.99, 3),
('Cadre photo bois', 14.99, 3),
('Vase en céramique', 34.99, 3),
('Tapis de yoga', 39.99, 4),
('Haltères 10kg (paire)', 49.99, 4),
('Corde à sauter', 14.99, 4),
('Brassière sport', 34.99, 4),
('Montre cardio', 79.99, 4),
('Sac de sport Nike', 44.99, 4),
('Crème hydratante bio', 22.99, 5),
('Sérum vitamine C', 34.99, 5),
('Palette maquillage', 44.99, 5),
('Parfum Eau de Toilette', 69.99, 5),
('Shampoing solide', 9.99, 5),
('Coffret soins visage', 59.99, 5);

-- Commandes (120) — réparties sur 2024-2025
INSERT INTO commandes (id_client, date_commande, statut) VALUES
-- Clients très actifs (champions)
(1, '2024-01-10', 'livree'), (1, '2024-03-22', 'livree'), (1, '2024-06-15', 'livree'),
(1, '2024-09-01', 'livree'), (1, '2024-12-05', 'livree'), (1, '2025-02-20', 'livree'),
(1, '2025-04-10', 'livree'),
(2, '2024-02-14', 'livree'), (2, '2024-05-30', 'livree'), (2, '2024-08-12', 'livree'),
(2, '2024-11-25', 'livree'), (2, '2025-01-15', 'livree'), (2, '2025-03-28', 'livree'),
(3, '2024-01-20', 'livree'), (3, '2024-04-18', 'livree'), (3, '2024-07-05', 'livree'),
(3, '2024-10-10', 'livree'), (3, '2025-01-22', 'livree'), (3, '2025-04-05', 'livree'),
-- Clients réguliers
(4, '2024-03-01', 'livree'), (4, '2024-07-15', 'livree'), (4, '2024-11-20', 'livree'),
(4, '2025-03-10', 'livree'),
(5, '2024-02-28', 'livree'), (5, '2024-06-10', 'livree'), (5, '2024-10-05', 'livree'),
(5, '2025-02-14', 'livree'),
(6, '2024-04-01', 'livree'), (6, '2024-08-20', 'livree'), (6, '2024-12-15', 'livree'),
(6, '2025-04-01', 'livree'),
(7, '2024-05-10', 'livree'), (7, '2024-09-25', 'livree'), (7, '2025-01-30', 'livree'),
(8, '2024-06-01', 'livree'), (8, '2024-10-15', 'livree'), (8, '2025-03-05', 'livree'),
(9, '2024-03-15', 'livree'), (9, '2024-07-28', 'livree'), (9, '2024-12-01', 'livree'),
(10, '2024-04-20', 'livree'), (10, '2024-08-08', 'livree'), (10, '2025-01-10', 'livree'),
-- Clients occasionnels
(11, '2024-05-01', 'livree'), (11, '2024-11-10', 'livree'),
(12, '2024-06-15', 'livree'), (12, '2025-02-20', 'livree'),
(13, '2024-07-01', 'livree'), (13, '2025-01-05', 'livree'),
(14, '2024-08-10', 'livree'), (14, '2025-03-15', 'livree'),
(15, '2024-09-01', 'livree'), (15, '2025-04-01', 'livree'),
(16, '2024-10-05', 'livree'), (16, '2025-02-28', 'livree'),
(17, '2024-11-01', 'livree'), (17, '2025-03-20', 'livree'),
(18, '2024-12-10', 'livree'), (18, '2025-04-12', 'livree'),
-- Clients inactifs / à risque
(19, '2024-01-25', 'livree'), (20, '2024-02-10', 'livree'),
(21, '2024-03-05', 'livree'), (22, '2024-04-15', 'livree'),
(23, '2024-05-20', 'livree'), (24, '2024-06-08', 'livree'),
(25, '2024-07-12', 'livree'), (26, '2024-08-01', 'livree'),
(27, '2024-09-15', 'livree'), (28, '2024-10-22', 'livree'),
(29, '2024-11-05', 'livree'), (30, '2024-12-18', 'livree'),
-- Clients récents (1 commande)
(31, '2025-01-05', 'livree'), (32, '2025-01-18', 'livree'),
(33, '2025-02-01', 'livree'), (34, '2025-02-14', 'livree'),
(35, '2025-03-01', 'livree'), (36, '2025-03-10', 'livree'),
(37, '2025-03-20', 'livree'), (38, '2025-03-28', 'livree'),
(39, '2025-04-01', 'livree'), (40, '2025-04-05', 'livree'),
-- Commandes annulées (pour diversité)
(41, '2025-04-10', 'annulee'), (42, '2025-04-12', 'annulee'),
-- Commandes en cours
(43, '2025-04-15', 'en_cours'), (44, '2025-04-18', 'en_cours'),
(45, '2025-04-20', 'en_cours'),
-- Quelques commandes supplémentaires pour volume
(1, '2025-04-22', 'livree'), (2, '2025-04-20', 'livree'),
(3, '2025-04-18', 'livree'), (5, '2025-04-15', 'livree'),
(6, '2025-04-12', 'livree'), (7, '2025-04-08', 'livree'),
(9, '2025-04-05', 'livree'), (10, '2025-04-02', 'livree'),
(4, '2025-04-25', 'livree'), (8, '2025-04-22', 'livree'),
(11, '2025-04-18', 'livree'), (12, '2025-04-15', 'livree'),
(46, '2025-03-05', 'livree'), (47, '2025-02-20', 'livree'),
(48, '2025-01-28', 'livree'), (49, '2025-04-01', 'livree'),
(50, '2025-03-15', 'livree'),
-- Dernières commandes pour enrichir
(13, '2025-04-10', 'livree'), (14, '2025-04-08', 'livree'),
(15, '2025-04-12', 'livree'), (16, '2025-04-06', 'livree'),
(17, '2025-04-03', 'livree'), (18, '2025-04-15', 'livree'),
(25, '2025-04-20', 'livree'), (30, '2025-04-18', 'livree'),
(19, '2025-04-22', 'livree'), (20, '2025-04-25', 'livree'),
(21, '2025-04-10', 'livree'), (22, '2025-04-12', 'livree'),
(23, '2025-04-08', 'livree'), (24, '2025-04-05', 'livree'),
(26, '2025-04-02', 'livree'), (27, '2025-04-15', 'livree'),
(28, '2025-04-18', 'livree'), (29, '2025-04-20', 'livree');

-- Lignes de commande (~200 lignes)
-- On associe des produits variés à chaque commande
INSERT INTO lignes_commande (id_commande, id_produit, quantite, prix_total) VALUES
-- Commandes client 1 (Alice - champion)
(1, 1, 1, 899.99), (1, 2, 1, 149.99),
(2, 7, 3, 89.97), (2, 9, 1, 139.99),
(3, 13, 2, 159.98), (3, 16, 3, 59.97),
(4, 25, 2, 45.98), (4, 26, 1, 34.99),
(5, 3, 1, 699.99), (5, 6, 1, 129.99),
(6, 19, 1, 39.99), (6, 22, 2, 69.98),
(7, 28, 1, 69.99), (7, 30, 1, 59.99),
-- Commandes client 2 (Bob)
(8, 1, 1, 899.99), (8, 5, 1, 299.99),
(9, 10, 1, 199.99), (9, 12, 1, 89.99),
(10, 15, 1, 149.99), (10, 18, 2, 69.98),
(11, 27, 1, 44.99), (11, 29, 3, 29.97),
(12, 4, 2, 179.98), (12, 6, 1, 129.99),
(13, 20, 1, 49.99), (13, 24, 1, 44.99),
-- Commandes client 3 (Clara)
(14, 9, 2, 279.98), (14, 11, 1, 49.99),
(15, 2, 1, 149.99), (15, 4, 1, 89.99),
(16, 17, 3, 44.97), (16, 14, 2, 49.98),
(17, 25, 1, 22.99), (17, 28, 1, 69.99),
(18, 1, 1, 899.99), (18, 3, 1, 699.99),
(19, 21, 2, 29.98), (19, 23, 1, 79.99),
-- Commandes client 4 (David)
(20, 8, 2, 119.98), (20, 7, 1, 29.99),
(21, 13, 1, 79.99), (21, 15, 1, 149.99),
(22, 26, 2, 69.98), (22, 30, 1, 59.99),
(23, 5, 1, 299.99), (23, 2, 1, 149.99),
-- Commandes client 5 (Emma)
(24, 3, 1, 699.99), (24, 1, 1, 899.99),
(25, 12, 1, 89.99), (25, 10, 1, 199.99),
(26, 19, 2, 79.98), (26, 22, 1, 34.99),
(27, 27, 2, 89.98), (27, 29, 4, 39.96),
-- Commandes client 6 (François)
(28, 9, 1, 139.99), (28, 11, 2, 99.98),
(29, 16, 5, 99.95), (29, 14, 1, 24.99),
(30, 5, 1, 299.99), (30, 6, 1, 129.99),
(31, 20, 2, 99.98), (31, 24, 1, 44.99),
-- Commandes client 7 (Gabrielle)
(32, 27, 1, 44.99), (32, 25, 2, 45.98),
(33, 8, 1, 59.99), (33, 7, 2, 59.98),
(34, 13, 1, 79.99), (34, 18, 1, 34.99),
-- Commandes client 8 (Hugo)
(35, 1, 1, 899.99), (35, 2, 1, 149.99),
(36, 15, 1, 149.99), (36, 17, 2, 29.98),
(37, 21, 3, 44.97), (37, 23, 1, 79.99),
-- Commandes client 9 (Isabelle)
(38, 10, 1, 199.99), (38, 12, 2, 179.98),
(39, 25, 3, 68.97), (39, 26, 1, 34.99),
(40, 4, 1, 89.99), (40, 6, 1, 129.99),
-- Commandes client 10 (Jules)
(41, 3, 1, 699.99), (41, 5, 1, 299.99),
(42, 19, 1, 39.99), (42, 20, 1, 49.99),
(43, 28, 2, 139.98), (43, 30, 1, 59.99),
-- Clients occasionnels (11-18)
(44, 7, 2, 59.98), (44, 9, 1, 139.99),
(45, 14, 3, 74.97), (45, 16, 2, 39.98),
(46, 1, 1, 899.99), (46, 4, 1, 89.99),
(47, 21, 1, 14.99), (47, 22, 2, 69.98),
(48, 11, 2, 99.98), (48, 8, 1, 59.99),
(49, 27, 1, 44.99), (49, 25, 3, 68.97),
(50, 13, 1, 79.99), (50, 15, 1, 149.99),
(51, 5, 1, 299.99), (51, 2, 1, 149.99),
(52, 30, 2, 119.98), (52, 26, 1, 34.99),
(53, 3, 1, 699.99),
(54, 10, 1, 199.99), (54, 9, 1, 139.99),
(55, 18, 2, 69.98), (55, 17, 1, 14.99),
(56, 24, 1, 44.99), (56, 20, 2, 99.98),
-- Clients inactifs (19-30)
(57, 7, 1, 29.99), (58, 12, 1, 89.99),
(59, 16, 2, 39.98), (60, 21, 1, 14.99),
(61, 28, 1, 69.99), (62, 4, 1, 89.99),
(63, 9, 1, 139.99), (64, 14, 2, 49.98),
(65, 25, 1, 22.99), (66, 1, 1, 899.99),
(67, 18, 1, 34.99), (68, 23, 1, 79.99),
-- Clients récents (31-40)
(69, 2, 1, 149.99), (70, 8, 2, 119.98),
(71, 13, 1, 79.99), (72, 19, 1, 39.99),
(73, 26, 2, 69.98), (74, 30, 1, 59.99),
(75, 6, 1, 129.99), (76, 11, 1, 49.99),
(77, 22, 2, 69.98), (78, 27, 1, 44.99),
-- Commandes annulées
(79, 15, 1, 149.99), (80, 3, 1, 699.99),
-- Commandes en cours
(81, 7, 3, 89.97), (82, 20, 1, 49.99),
(83, 29, 5, 49.95),
-- Commandes supplémentaires
(84, 5, 1, 299.99), (84, 2, 1, 149.99),
(85, 10, 1, 199.99), (85, 12, 1, 89.99),
(86, 9, 1, 139.99), (86, 7, 2, 59.98),
(87, 25, 2, 45.98), (87, 28, 1, 69.99),
(88, 1, 1, 899.99), (88, 6, 1, 129.99),
(89, 15, 1, 149.99), (89, 13, 1, 79.99),
(90, 3, 1, 699.99),
(91, 4, 2, 179.98), (91, 2, 1, 149.99),
(92, 19, 1, 39.99), (92, 21, 2, 29.98),
(93, 27, 1, 44.99), (93, 26, 2, 69.98),
(94, 11, 2, 99.98), (94, 8, 1, 59.99),
(95, 16, 3, 59.97), (95, 14, 1, 24.99),
(96, 22, 1, 34.99), (96, 24, 1, 44.99),
-- Dernières commandes enrichissement
(97, 5, 1, 299.99), (97, 1, 1, 899.99),
(98, 20, 2, 99.98), (98, 23, 1, 79.99),
(99, 30, 1, 59.99), (99, 29, 2, 19.98),
(100, 7, 4, 119.96), (100, 9, 1, 139.99),
(101, 15, 1, 149.99), (101, 13, 1, 79.99),
(102, 26, 1, 34.99), (102, 25, 2, 45.98),
(103, 3, 1, 699.99), (103, 6, 1, 129.99),
(104, 12, 1, 89.99), (104, 10, 1, 199.99),
(105, 18, 2, 69.98), (105, 16, 1, 19.99),
(106, 28, 1, 69.99), (106, 27, 1, 44.99),
(107, 9, 2, 279.98), (107, 11, 1, 49.99),
(108, 4, 1, 89.99), (108, 2, 1, 149.99),
(109, 21, 1, 14.99), (109, 19, 2, 79.98),
(110, 5, 1, 299.99), (110, 1, 1, 899.99),
(111, 14, 3, 74.97), (111, 17, 2, 29.98),
(112, 22, 2, 69.98), (112, 24, 1, 44.99),
(113, 8, 1, 59.99), (113, 7, 3, 89.97),
(114, 30, 1, 59.99), (114, 29, 2, 19.98),
(115, 20, 1, 49.99), (115, 23, 1, 79.99),
(116, 25, 2, 45.98), (116, 26, 1, 34.99);

-- ============================================================
-- PARTIE 3 : REQUETES SELECT (minimum 5 avec WHERE, GROUP BY, HAVING, ORDER BY, LIMIT)
-- ============================================================

-- REQUETE 1 : Top 10 clients par chiffre d'affaires (GROUP BY + ORDER BY + LIMIT)
SELECT c.id_client, c.nom, c.pays,
       SUM(lc.prix_total) AS ca_total,
       COUNT(DISTINCT co.id_commande) AS nb_commandes
FROM clients c
JOIN commandes co ON c.id_client = co.id_client
JOIN lignes_commande lc ON co.id_commande = lc.id_commande
WHERE co.statut = 'livree'
GROUP BY c.id_client, c.nom, c.pays
ORDER BY ca_total DESC
LIMIT 10;

-- REQUETE 2 : CA par catégorie avec filtre > 500€ (GROUP BY + HAVING)
SELECT cat.nom_categorie,
       COUNT(DISTINCT lc.id_ligne) AS nb_ventes,
       SUM(lc.prix_total) AS ca_categorie
FROM categories cat
JOIN produits p ON cat.id_categorie = p.id_categorie
JOIN lignes_commande lc ON p.id_produit = lc.id_produit
GROUP BY cat.nom_categorie
HAVING ca_categorie > 500
ORDER BY ca_categorie DESC;

-- REQUETE 3 : Clients français ayant commandé en 2025 (WHERE + JOIN 3 tables)
SELECT DISTINCT c.id_client, c.nom, c.email
FROM clients c
JOIN commandes co ON c.id_client = co.id_client
JOIN lignes_commande lc ON co.id_commande = lc.id_commande
WHERE c.pays = 'France'
  AND co.date_commande >= '2025-01-01'
  AND co.statut = 'livree'
ORDER BY c.nom;

-- REQUETE 4 : Panier moyen par pays (GROUP BY + ORDER BY)
SELECT c.pays,
       ROUND(AVG(montant_cmd), 2) AS panier_moyen,
       COUNT(*) AS nb_commandes
FROM clients c
JOIN (
    SELECT co.id_client, co.id_commande,
           SUM(lc.prix_total) AS montant_cmd
    FROM commandes co
    JOIN lignes_commande lc ON co.id_commande = lc.id_commande
    WHERE co.statut = 'livree'
    GROUP BY co.id_client, co.id_commande
) sub ON c.id_client = sub.id_client
GROUP BY c.pays
ORDER BY panier_moyen DESC;

-- REQUETE 5 : Produits jamais commandés (SOUS-REQUETE)
SELECT p.id_produit, p.nom_produit, p.prix_unitaire, cat.nom_categorie
FROM produits p
JOIN categories cat ON p.id_categorie = cat.id_categorie
WHERE p.id_produit NOT IN (
    SELECT DISTINCT id_produit FROM lignes_commande
)
ORDER BY p.nom_produit;

-- REQUETE 6 (BONUS) : Evolution mensuelle du CA avec CTE
WITH ca_mensuel AS (
    SELECT DATE_FORMAT(co.date_commande, '%Y-%m') AS mois,
           SUM(lc.prix_total) AS ca
    FROM commandes co
    JOIN lignes_commande lc ON co.id_commande = lc.id_commande
    WHERE co.statut = 'livree'
    GROUP BY DATE_FORMAT(co.date_commande, '%Y-%m')
)
SELECT mois, ca,
       ROUND(ca - LAG(ca) OVER (ORDER BY mois), 2) AS variation
FROM ca_mensuel
ORDER BY mois;

-- ============================================================
-- PARTIE 4 : VUE (CREATE VIEW)
-- ============================================================

CREATE VIEW vue_rfm_base AS
SELECT
    c.id_client,
    c.nom,
    c.email,
    c.pays,
    DATEDIFF(CURDATE(), MAX(co.date_commande)) AS recence_jours,
    COUNT(DISTINCT co.id_commande) AS frequence,
    ROUND(SUM(lc.prix_total), 2) AS montant_total
FROM clients c
JOIN commandes co ON c.id_client = co.id_client
JOIN lignes_commande lc ON co.id_commande = lc.id_commande
WHERE co.statut = 'livree'
GROUP BY c.id_client, c.nom, c.email, c.pays;

-- Vérification de la vue
SELECT * FROM vue_rfm_base ORDER BY montant_total DESC LIMIT 10;

-- ============================================================
-- PARTIE 5 : FONCTION STOCKEE
-- ============================================================

DELIMITER //

CREATE FUNCTION score_rfm(valeur DECIMAL(10,2), q1 DECIMAL(10,2), q2 DECIMAL(10,2), q3 DECIMAL(10,2))
RETURNS INT
DETERMINISTIC
BEGIN
    -- Attribue un score de 1 à 4 selon les quartiles
    IF valeur <= q1 THEN RETURN 1;
    ELSEIF valeur <= q2 THEN RETURN 2;
    ELSEIF valeur <= q3 THEN RETURN 3;
    ELSE RETURN 4;
    END IF;
END //

DELIMITER ;

-- Test de la fonction
SELECT score_rfm(150.00, 100.00, 200.00, 300.00) AS test_score;
