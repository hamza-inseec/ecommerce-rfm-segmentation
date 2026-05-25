"""
Pipeline Python - Segmentation RFM E-commerce
==============================================
Ce script :
1. Se connecte à la base MySQL ecommerce_rfm
2. Extrait les données avec Pandas
3. Enrichit via l'API RestCountries (devise, région)
4. Calcule les scores RFM (Récence, Fréquence, Montant)
5. Écrit les résultats dans une nouvelle table MySQL
"""

import pandas as pd
import mysql.connector
from mysql.connector import Error
import requests
import os
from dotenv import load_dotenv
from datetime import datetime

# Charger les variables d'environnement
load_dotenv()

# ============================================================
# 1. CONNEXION A LA BASE DE DONNEES
# ============================================================

def get_db_connection():
    """Crée et retourne une connexion MySQL."""
    try:
        connection = mysql.connector.connect(
            host=os.getenv('DB_HOST', 'localhost'),
            user=os.getenv('DB_USER', 'root'),
            password=os.getenv('DB_PASSWORD', ''),
            database=os.getenv('DB_NAME', 'ecommerce_rfm'),
            charset='utf8mb4'
        )
        if connection.is_connected():
            print("✅ Connexion MySQL réussie")
        return connection
    except Error as e:
        print(f"❌ Erreur de connexion : {e}")
        return None


# ============================================================
# 2. EXTRACTION DES DONNEES AVEC PANDAS
# ============================================================

def extraire_donnees_rfm(connection):
    """
    Extrait les données RFM de base depuis la vue SQL.
    
    Parameters:
        connection: connexion MySQL active
    
    Returns:
        DataFrame avec id_client, nom, email, pays,
        recence_jours, frequence, montant_total
    """
    query = "SELECT * FROM vue_rfm_base"
    df = pd.read_sql(query, connection)
    print(f"📊 {len(df)} clients extraits de la base")
    print(f"   Colonnes : {list(df.columns)}")
    return df


# ============================================================
# 3. ENRICHISSEMENT VIA API EXTERNE (RestCountries)
# ============================================================

def enrichir_pays(df, colonne_pays='pays'):
    """
    Enrichit le DataFrame avec des infos pays via l'API RestCountries.
    Ajoute : devise, capitale, region, sous_region.
    
    Parameters:
        df: DataFrame contenant une colonne pays
        colonne_pays: nom de la colonne pays (défaut 'pays')
    
    Returns:
        DataFrame enrichi avec les colonnes supplémentaires
    """
    pays_uniques = df[colonne_pays].unique()
    infos_pays = {}
    
    print(f"\n🌍 Enrichissement pays via API RestCountries...")
    
    for pays in pays_uniques:
        try:
            url = f"https://restcountries.com/v3.1/name/{pays}?fullText=true"
            response = requests.get(url, timeout=5)
            
            if response.status_code == 200:
                data = response.json()[0]
                # Extraire la devise principale
                devises = data.get('currencies', {})
                devise_code = list(devises.keys())[0] if devises else 'N/A'
                devise_nom = devises[devise_code]['name'] if devise_code != 'N/A' else 'N/A'
                
                infos_pays[pays] = {
                    'devise': devise_code,
                    'devise_nom': devise_nom,
                    'capitale': data.get('capital', ['N/A'])[0],
                    'region': data.get('region', 'N/A'),
                    'sous_region': data.get('subregion', 'N/A')
                }
                print(f"   ✅ {pays} → {devise_code}, {data.get('capital', ['N/A'])[0]}")
            else:
                infos_pays[pays] = {
                    'devise': 'EUR', 'devise_nom': 'Euro',
                    'capitale': 'N/A', 'region': 'Europe',
                    'sous_region': 'Western Europe'
                }
                print(f"   ⚠️ {pays} → données par défaut (API status {response.status_code})")
                
        except requests.exceptions.RequestException as e:
            # Fallback si l'API est inaccessible
            infos_pays[pays] = {
                'devise': 'EUR', 'devise_nom': 'Euro',
                'capitale': 'N/A', 'region': 'Europe',
                'sous_region': 'Western Europe'
            }
            print(f"   ⚠️ {pays} → données par défaut (erreur réseau)")
    
    # Mapper les infos enrichies sur le DataFrame
    df['devise'] = df[colonne_pays].map(lambda x: infos_pays[x]['devise'])
    df['capitale'] = df[colonne_pays].map(lambda x: infos_pays[x]['capitale'])
    df['region'] = df[colonne_pays].map(lambda x: infos_pays[x]['region'])
    df['sous_region'] = df[colonne_pays].map(lambda x: infos_pays[x]['sous_region'])
    
    print(f"   📍 {len(pays_uniques)} pays enrichis")
    return df


# ============================================================
# 4. ALGORITHME RFM — SCORING & SEGMENTATION
# ============================================================

def calculer_scores_rfm(df, nb_segments=4):
    """
    Calcule les scores RFM et attribue un segment marketing à chaque client.
    
    Méthode : découpage en quartiles (1 = moins bon, 4 = meilleur)
    Attention : pour la Récence, un score élevé = récence FAIBLE (achat récent)
    
    Parameters:
        df: DataFrame avec recence_jours, frequence, montant_total
        nb_segments: nombre de quantiles (défaut 4)
    
    Returns:
        DataFrame enrichi avec score_r, score_f, score_m, score_rfm, segment
    """
    print(f"\n🧮 Calcul des scores RFM ({nb_segments} quartiles)...")
    
    # Score Récence (inversé : moins de jours = meilleur score)
    df['score_r'] = pd.qcut(
        df['recence_jours'], q=nb_segments, labels=range(nb_segments, 0, -1)
    ).astype(int)
    
    # Score Fréquence (plus de commandes = meilleur score)
    df['score_f'] = pd.qcut(
        df['frequence'].rank(method='first'), q=nb_segments, labels=range(1, nb_segments + 1)
    ).astype(int)
    
    # Score Montant (plus de dépenses = meilleur score)
    df['score_m'] = pd.qcut(
        df['montant_total'].rank(method='first'), q=nb_segments, labels=range(1, nb_segments + 1)
    ).astype(int)
    
    # Score RFM combiné (concaténation des 3 scores)
    df['score_rfm'] = df['score_r'].astype(str) + df['score_f'].astype(str) + df['score_m'].astype(str)
    
    # Score global (somme pour classement simple)
    df['score_global'] = df['score_r'] + df['score_f'] + df['score_m']
    
    # Segmentation marketing basée sur les scores
    df['segment'] = df.apply(attribuer_segment, axis=1)
    
    print(f"   ✅ Scores calculés pour {len(df)} clients")
    print(f"\n📋 Répartition des segments :")
    print(df['segment'].value_counts().to_string())
    
    return df


def attribuer_segment(row):
    """
    Attribue un segment marketing en fonction des scores RFM.
    
    Parameters:
        row: ligne du DataFrame avec score_r, score_f, score_m
    
    Returns:
        str: nom du segment
    """
    r, f, m = row['score_r'], row['score_f'], row['score_m']
    
    if r >= 3 and f >= 3 and m >= 3:
        return 'Champions'
    elif r >= 3 and f >= 2 and m >= 2:
        return 'Clients fidèles'
    elif r >= 3 and f <= 2:
        return 'Nouveaux clients'
    elif r == 2 and f >= 2:
        return 'À risque'
    elif r <= 2 and f >= 3:
        return 'En hibernation'
    elif r <= 1 and f <= 2 and m <= 2:
        return 'Perdus'
    else:
        return 'À développer'


# ============================================================
# 5. ECRITURE DES RESULTATS DANS MYSQL
# ============================================================

def ecrire_resultats_mysql(df, connection):
    """
    Crée une table rfm_segments et y insère les résultats.
    
    Parameters:
        df: DataFrame avec les scores RFM et segments
        connection: connexion MySQL active
    """
    cursor = connection.cursor()
    
    # Créer la table de résultats
    cursor.execute("DROP TABLE IF EXISTS rfm_segments")
    cursor.execute("""
        CREATE TABLE rfm_segments (
            id_client INT PRIMARY KEY,
            nom VARCHAR(100),
            email VARCHAR(150),
            pays VARCHAR(50),
            devise VARCHAR(10),
            region VARCHAR(50),
            recence_jours INT,
            frequence INT,
            montant_total DECIMAL(10,2),
            score_r INT,
            score_f INT,
            score_m INT,
            score_rfm VARCHAR(5),
            score_global INT,
            segment VARCHAR(50),
            date_analyse DATE,
            FOREIGN KEY (id_client) REFERENCES clients(id_client)
        )
    """)
    
    # Insérer les données
    insert_query = """
        INSERT INTO rfm_segments 
        (id_client, nom, email, pays, devise, region,
         recence_jours, frequence, montant_total,
         score_r, score_f, score_m, score_rfm, score_global,
         segment, date_analyse)
        VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
    """
    
    today = datetime.now().strftime('%Y-%m-%d')
    
    for _, row in df.iterrows():
        values = (
            int(row['id_client']), row['nom'], row['email'], row['pays'],
            row['devise'], row['region'],
            int(row['recence_jours']), int(row['frequence']),
            float(row['montant_total']),
            int(row['score_r']), int(row['score_f']), int(row['score_m']),
            row['score_rfm'], int(row['score_global']),
            row['segment'], today
        )
        cursor.execute(insert_query, values)
    
    connection.commit()
    print(f"\n💾 {len(df)} lignes insérées dans la table rfm_segments")
    cursor.close()


# ============================================================
# 6. MAIN — EXECUTION DU PIPELINE
# ============================================================

if __name__ == "__main__":
    print("=" * 60)
    print("🚀 PIPELINE RFM — Segmentation Client E-commerce")
    print("=" * 60)
    
    # Étape 1 : Connexion
    conn = get_db_connection()
    if conn is None:
        exit("Impossible de se connecter à la base.")
    
    try:
        # Étape 2 : Extraction
        df_rfm = extraire_donnees_rfm(conn)
        
        # Étape 3 : Enrichissement API
        df_rfm = enrichir_pays(df_rfm)
        
        # Étape 4 : Scoring RFM
        df_rfm = calculer_scores_rfm(df_rfm)
        
        # Aperçu des résultats
        print(f"\n📊 Aperçu des résultats :")
        print(df_rfm[['nom', 'pays', 'devise', 'score_rfm', 'segment']].head(10).to_string())
        
        # Étape 5 : Écriture en base
        ecrire_resultats_mysql(df_rfm, conn)
        
        print("\n" + "=" * 60)
        print("✅ Pipeline terminé avec succès !")
        print("=" * 60)
        
    except Exception as e:
        print(f"\n❌ Erreur dans le pipeline : {e}")
        raise
    finally:
        if conn.is_connected():
            conn.close()
            print("🔌 Connexion MySQL fermée")
