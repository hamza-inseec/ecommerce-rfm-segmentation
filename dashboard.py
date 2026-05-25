"""
Dashboard Interactif — Segmentation RFM E-commerce
====================================================
Dashboard Plotly Dash avec :
- 3 KPIs principaux
- 2+ graphiques interactifs
- Filtres (Dropdown pays, Dropdown segment)
- Callbacks de mise à jour
"""

import dash
from dash import dcc, html, Input, Output, dash_table
import plotly.express as px
import plotly.graph_objects as go
import pandas as pd
import mysql.connector
import os
from dotenv import load_dotenv

load_dotenv()

# ============================================================
# CONNEXION ET CHARGEMENT DES DONNEES
# ============================================================

def charger_donnees():
    """Charge les données RFM depuis MySQL."""
    try:
        conn = mysql.connector.connect(
            host=os.getenv('DB_HOST', 'localhost'),
            user=os.getenv('DB_USER', 'root'),
            password=os.getenv('DB_PASSWORD', ''),
            database=os.getenv('DB_NAME', 'ecommerce_rfm'),
            charset='utf8mb4'
        )
        df = pd.read_sql("SELECT * FROM rfm_segments", conn)
        conn.close()
        return df
    except Exception as e:
        print(f"Erreur chargement : {e}")
        return pd.DataFrame()


df = charger_donnees()

# ============================================================
# INITIALISATION DE L'APP DASH
# ============================================================

app = dash.Dash(__name__)
app.title = "Dashboard RFM — E-commerce"

# Palette de couleurs par segment
COLORS_SEGMENT = {
    'Champions': '#1D9E75',
    'Clients fidèles': '#378ADD',
    'Nouveaux clients': '#7F77DD',
    'À risque': '#EF9F27',
    'En hibernation': '#D85A30',
    'Perdus': '#E24B4A',
    'À développer': '#888780'
}

# ============================================================
# LAYOUT DU DASHBOARD
# ============================================================

app.layout = html.Div(style={
    'fontFamily': '"Segoe UI", Arial, sans-serif',
    'backgroundColor': '#f5f7fa',
    'padding': '24px',
    'maxWidth': '1200px',
    'margin': '0 auto'
}, children=[

    # Titre
    html.H1("🎯 Dashboard RFM — Segmentation Client E-commerce",
            style={'textAlign': 'center', 'color': '#2c3e50', 'marginBottom': '8px'}),
    html.P("Analyse du comportement d'achat et segmentation marketing",
           style={'textAlign': 'center', 'color': '#7f8c8d', 'marginBottom': '24px'}),

    # ---- FILTRES INTERACTIFS ----
    html.Div(style={
        'display': 'flex', 'gap': '20px', 'marginBottom': '24px',
        'backgroundColor': 'white', 'padding': '16px', 'borderRadius': '8px',
        'boxShadow': '0 1px 3px rgba(0,0,0,0.08)'
    }, children=[
        html.Div(style={'flex': '1'}, children=[
            html.Label("🌍 Filtrer par pays", style={'fontWeight': '600', 'marginBottom': '4px'}),
            dcc.Dropdown(
                id='filtre-pays',
                options=[{'label': 'Tous les pays', 'value': 'all'}] +
                        [{'label': p, 'value': p} for p in sorted(df['pays'].unique())],
                value='all',
                clearable=False,
                style={'borderRadius': '6px'}
            )
        ]),
        html.Div(style={'flex': '1'}, children=[
            html.Label("📊 Filtrer par segment", style={'fontWeight': '600', 'marginBottom': '4px'}),
            dcc.Dropdown(
                id='filtre-segment',
                options=[{'label': 'Tous les segments', 'value': 'all'}] +
                        [{'label': s, 'value': s} for s in sorted(df['segment'].unique())],
                value='all',
                clearable=False,
                style={'borderRadius': '6px'}
            )
        ]),
    ]),

    # ---- KPIs ----
    html.Div(id='kpis-container', style={
        'display': 'flex', 'gap': '16px', 'marginBottom': '24px'
    }),

    # ---- GRAPHIQUES (ligne 1) ----
    html.Div(style={'display': 'flex', 'gap': '16px', 'marginBottom': '16px'}, children=[
        html.Div(style={
            'flex': '1', 'backgroundColor': 'white', 'borderRadius': '8px',
            'padding': '16px', 'boxShadow': '0 1px 3px rgba(0,0,0,0.08)'
        }, children=[
            dcc.Graph(id='graph-segments')
        ]),
        html.Div(style={
            'flex': '1', 'backgroundColor': 'white', 'borderRadius': '8px',
            'padding': '16px', 'boxShadow': '0 1px 3px rgba(0,0,0,0.08)'
        }, children=[
            dcc.Graph(id='graph-scatter-rfm')
        ]),
    ]),

    # ---- GRAPHIQUES (ligne 2) ----
    html.Div(style={
        'backgroundColor': 'white', 'borderRadius': '8px',
        'padding': '16px', 'boxShadow': '0 1px 3px rgba(0,0,0,0.08)',
        'marginBottom': '16px'
    }, children=[
        dcc.Graph(id='graph-ca-pays')
    ]),

    # ---- TABLEAU DETAIL ----
    html.Div(style={
        'backgroundColor': 'white', 'borderRadius': '8px',
        'padding': '16px', 'boxShadow': '0 1px 3px rgba(0,0,0,0.08)'
    }, children=[
        html.H3("📋 Détail des clients", style={'color': '#2c3e50', 'marginBottom': '12px'}),
        dash_table.DataTable(
            id='table-clients',
            columns=[
                {'name': 'Client', 'id': 'nom'},
                {'name': 'Pays', 'id': 'pays'},
                {'name': 'Récence (j)', 'id': 'recence_jours'},
                {'name': 'Fréquence', 'id': 'frequence'},
                {'name': 'Montant (€)', 'id': 'montant_total', 'type': 'numeric',
                 'format': dash_table.FormatTemplate.money(2)},
                {'name': 'Score RFM', 'id': 'score_rfm'},
                {'name': 'Segment', 'id': 'segment'},
            ],
            style_table={'overflowX': 'auto'},
            style_header={
                'backgroundColor': '#2c3e50', 'color': 'white',
                'fontWeight': '600', 'textAlign': 'center'
            },
            style_cell={
                'textAlign': 'center', 'padding': '8px',
                'fontFamily': '"Segoe UI", sans-serif', 'fontSize': '13px'
            },
            style_data_conditional=[
                {'if': {'filter_query': '{segment} = Champions'},
                 'backgroundColor': '#e1f5ee', 'color': '#0F6E56'},
                {'if': {'filter_query': '{segment} = Perdus'},
                 'backgroundColor': '#fcebeb', 'color': '#A32D2D'},
            ],
            page_size=10,
            sort_action='native',
            filter_action='native',
        )
    ])
])


# ============================================================
# CALLBACKS — MISE A JOUR DU DASHBOARD
# ============================================================

@app.callback(
    [Output('kpis-container', 'children'),
     Output('graph-segments', 'figure'),
     Output('graph-scatter-rfm', 'figure'),
     Output('graph-ca-pays', 'figure'),
     Output('table-clients', 'data')],
    [Input('filtre-pays', 'value'),
     Input('filtre-segment', 'value')]
)
def update_dashboard(pays, segment):
    """
    Callback principal : met à jour tous les éléments du dashboard
    en fonction des filtres sélectionnés.
    """
    # Filtrer les données
    dff = df.copy()
    if pays != 'all':
        dff = dff[dff['pays'] == pays]
    if segment != 'all':
        dff = dff[dff['segment'] == segment]

    # ---- KPIs ----
    nb_clients = len(dff)
    ca_total = dff['montant_total'].sum()
    panier_moyen = dff['montant_total'].mean() if nb_clients > 0 else 0
    score_moyen = dff['score_global'].mean() if nb_clients > 0 else 0

    def kpi_card(titre, valeur, icone, couleur):
        return html.Div(style={
            'flex': '1', 'backgroundColor': 'white', 'borderRadius': '8px',
            'padding': '20px', 'textAlign': 'center',
            'boxShadow': '0 1px 3px rgba(0,0,0,0.08)',
            'borderTop': f'3px solid {couleur}'
        }, children=[
            html.Div(icone, style={'fontSize': '28px', 'marginBottom': '4px'}),
            html.Div(valeur, style={
                'fontSize': '24px', 'fontWeight': '700', 'color': couleur
            }),
            html.Div(titre, style={'fontSize': '13px', 'color': '#7f8c8d'})
        ])

    kpis = [
        kpi_card("Clients", f"{nb_clients}", "👥", "#378ADD"),
        kpi_card("CA Total", f"{ca_total:,.0f} €", "💰", "#1D9E75"),
        kpi_card("Panier moyen", f"{panier_moyen:,.0f} €", "🛒", "#7F77DD"),
        kpi_card("Score RFM moyen", f"{score_moyen:.1f}/12", "⭐", "#EF9F27"),
    ]

    # ---- Graphique 1 : Répartition des segments (donut) ----
    seg_counts = dff['segment'].value_counts().reset_index()
    seg_counts.columns = ['segment', 'count']
    
    fig_segments = px.pie(
        seg_counts, values='count', names='segment',
        color='segment', color_discrete_map=COLORS_SEGMENT,
        hole=0.45, title='Répartition des segments RFM'
    )
    fig_segments.update_traces(textposition='inside', textinfo='label+percent')
    fig_segments.update_layout(
        font_family='"Segoe UI", sans-serif',
        plot_bgcolor='white', paper_bgcolor='white',
        margin=dict(t=50, b=20, l=20, r=20),
        showlegend=False
    )

    # ---- Graphique 2 : Scatter Fréquence vs Montant ----
    fig_scatter = px.scatter(
        dff, x='frequence', y='montant_total',
        size='score_global', color='segment',
        color_discrete_map=COLORS_SEGMENT,
        hover_name='nom',
        hover_data=['pays', 'recence_jours', 'score_rfm'],
        title='Fréquence vs Montant total par client',
        labels={'frequence': 'Fréquence (nb commandes)',
                'montant_total': 'Montant total (€)'}
    )
    fig_scatter.update_layout(
        font_family='"Segoe UI", sans-serif',
        plot_bgcolor='#fafbfc', paper_bgcolor='white',
        margin=dict(t=50, b=40, l=50, r=20),
    )

    # ---- Graphique 3 : CA par pays (barres) ----
    ca_pays = dff.groupby('pays').agg(
        ca=('montant_total', 'sum'),
        nb=('id_client', 'count')
    ).reset_index().sort_values('ca', ascending=True)
    
    fig_ca_pays = px.bar(
        ca_pays, x='ca', y='pays', orientation='h',
        color='ca', color_continuous_scale=['#85B7EB', '#185FA5'],
        text=ca_pays['ca'].apply(lambda x: f'{x:,.0f} €'),
        title='Chiffre d\'affaires par pays',
        labels={'ca': 'CA (€)', 'pays': ''}
    )
    fig_ca_pays.update_traces(textposition='outside')
    fig_ca_pays.update_layout(
        font_family='"Segoe UI", sans-serif',
        plot_bgcolor='#fafbfc', paper_bgcolor='white',
        margin=dict(t=50, b=40, l=80, r=40),
        coloraxis_showscale=False, height=300
    )

    # ---- Tableau ----
    table_data = dff[['nom', 'pays', 'recence_jours', 'frequence',
                       'montant_total', 'score_rfm', 'segment']].to_dict('records')

    return kpis, fig_segments, fig_scatter, fig_ca_pays, table_data


# ============================================================
# LANCEMENT
# ============================================================

if __name__ == '__main__':
    print("🚀 Dashboard RFM disponible sur http://127.0.0.1:8050")
    app.run(debug=True)
