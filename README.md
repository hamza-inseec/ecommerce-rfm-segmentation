# 🎯 Segmentation RFM — E-commerce

**Projet Final Algo & Bases de Données** — MSc2 Manager Data Marketing, INSEEC 2026

## Problématique

> Comment segmenter les clients d'un e-commerce selon leur comportement d'achat (Récence, Fréquence, Montant) pour optimiser les campagnes marketing ciblées ?

L'analyse RFM permet d'identifier les clients champions, ceux à risque de churn, et ceux à développer — afin d'adapter les actions marketing (fidélisation, réactivation, upsell).

## Architecture de la base de données

![Schéma de la base](schema_bdd.png)

**5 tables** avec une relation **many-to-many** entre `produits` et `commandes` via `lignes_commande` :

| Table | Description |
|-------|-------------|
| `clients` | Informations client (nom, email, pays, date d'inscription) |
| `categories` | Catégories de produits (Électronique, Mode, etc.) |
| `produits` | Catalogue produits avec prix et catégorie |
| `commandes` | Historique des commandes avec statut |
| `lignes_commande` | Détail des produits par commande (table de jonction M:N) |
| `rfm_segments` | Résultats de la segmentation (générée par le pipeline Python) |

## Stack technique

| Composant | Technologie |
|-----------|-------------|
| Base de données | MySQL 8+ |
| Modélisation | dbdiagram.io |
| Pipeline | Python 3.10+ / Pandas |
| API externe | RestCountries (enrichissement devise/région) |
| Algorithme | Segmentation RFM par quartiles |
| Dashboard | Plotly Dash |

## Installation et exécution

### 1. Cloner le repo

```bash
git clone https://github.com/VOTRE_USERNAME/ecommerce-rfm-segmentation.git
cd ecommerce-rfm-segmentation
```

### 2. Installer les dépendances

```bash
pip install -r requirements.txt
```

### 3. Configurer la base de données

```bash
cp .env.example .env
# Modifier .env avec vos identifiants MySQL
```

### 4. Créer la base et insérer les données

```bash
mysql -u root -p < schema.sql
```

### 5. Lancer le pipeline Python

```bash
python pipeline.py
```

### 6. Lancer le dashboard

```bash
python dashboard.py
# Ouvrir http://127.0.0.1:8050
```

## Fonctionnalités SQL notables

- **Vue** `vue_rfm_base` : agrège les métriques RFM par client
- **Fonction** `score_rfm()` : attribue un score par quartile
- **CTE** : évolution mensuelle du CA avec variation
- **Jointure 3+ tables** : clients ↔ commandes ↔ lignes_commande ↔ produits ↔ catégories
- **Sous-requête** : détection des produits jamais commandés

## Segments RFM

| Segment | Description | Action marketing |
|---------|-------------|-----------------|
| Champions | R↑ F↑ M↑ | Récompenser, programme VIP |
| Clients fidèles | R↑ F↑ M~ | Upsell, cross-sell |
| Nouveaux clients | R↑ F↓ | Onboarding, 2e achat |
| À risque | R~ F↑ | Campagne de réactivation |
| En hibernation | R↓ F↑ | Offre de retour |
| Perdus | R↓ F↓ M↓ | Win-back ou abandon |
| À développer | Mixte | Personnalisation |

## Dashboard

Le dashboard interactif permet de :
- Visualiser la répartition des segments (donut chart)
- Explorer le scatter Fréquence vs Montant par client
- Comparer le CA par pays
- Filtrer par pays et par segment (2 dropdowns avec callbacks)
- Consulter le tableau détaillé des clients avec tri et recherche

---

*Projet réalisé dans le cadre du MSc2 Manager Data Marketing - Hamza Agoumi - INSEEC Lyon, 2026.*
