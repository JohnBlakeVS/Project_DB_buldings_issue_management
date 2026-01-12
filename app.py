import io
from datetime import date, timedelta

import pandas as pd
import streamlit as st

from db import df_query

# ========================================================
# configurations de la page
# ========================================================
st.set_page_config(page_title="Residential Issues - Dashboard", layout="wide")
st.title("🏠 Systeme de gestion des problemes residentiels")



# ========================================================
# Barre laterale - filtrage et simulation de login
# ========================================================
st.sidebar.header("Connexion (demo)")
role = st.sidebar.selectbox("Role", ["Admin", "Manager", "Locataire", "Entreprise"])

tenants_df = df_query("""
    SELECT 
    tenant_id, first_name, last_name 
    FROM tenants 
    ORDER BY last_name, first_name;
    """)
contractors_df = df_query("""
    SELECT contractor_id, company_name 
    FROM contractors 
    ORDER BY contractor_id;
    """)

selected_tenant_id = None
selected_contractor_id = None

# ==== requetes pour afficher les locataires et entreprises dans la sidebar ====
if role == "Locataire":
    selected_tenant_id = st.sidebar.selectbox(
        "Locataire",
        tenants_df["tenant_id"].tolist(),
        format_func=lambda x: tenants_df.set_index("tenant_id").loc[x, "first_name"]
                            + " "
                            + tenants_df.set_index("tenant_id").loc[x, "last_name"],
    )

if role == "Entreprise":
    selected_contractor_id = st.sidebar.selectbox(
        "Entreprise",
        contractors_df["contractor_id"].tolist(),
        format_func=lambda x: contractors_df.set_index("contractor_id").loc[x, "company_name"],
    )
    
# ========================================================
# Bandeau "utilisateur connecte" affichage de ses donnees personelles
# ========================================================

def render_profile(role: str, tenant_id: int | None, contractor_id: int | None):
    if role == "Locataire" and tenant_id:
        profile = df_query("""
            SELECT
              t.tenant_id,
              t.first_name,
              t.last_name,
              t.email,
              t.phone,
              t.has_keys,
              t.access_notes,
              u.unit_number,
              u.floor,
              b.name  AS building_name,
              b.address,
              b.city,
              b.postal_code
            FROM tenants t
            JOIN units u      ON u.unit_id = t.unit_id
            JOIN buildings b  ON b.building_id = u.building_id
            WHERE t.tenant_id = :tenant_id
        """, {"tenant_id": tenant_id})

        if profile.empty:
            st.warning("Profil locataire introuvable.")
            return

        p = profile.iloc[0]
        st.markdown("### 👤 Informations Personnelles")
        c1, c2, c3 = st.columns([1.2, 1.2, 1.6])

        with c1:
            st.markdown(f"**Nom**  \n{p['first_name']} {p['last_name']}")
            st.markdown("**Role**")
            st.caption("Locataire")

        with c2:
            st.markdown(f"**Email**  \n{p['email']}")
            st.markdown(f"**Telephone**  \n{p['phone'] if p['phone'] else '—'}")
            st.markdown(f"**en possession des Cles**  \n{'✅ Oui' if p['has_keys'] else '❌ Non'}")

        with c3:
            st.markdown(f"**Immeuble**  \n{p['building_name']}")
            st.markdown(f"**Adresse**  \n{p['address']}, {p['postal_code']} {p['city']}")
            st.markdown(f"**Appartement**  \n{p['unit_number']} (etage {p['floor'] if pd.notna(p['floor']) else '—'})")
            st.markdown(f"**Notes acces**  \n{p['access_notes'] if p['access_notes'] else '—'}")
            
        st.divider()

    elif role == "Entreprise" and contractor_id:
        profile = df_query("""
            SELECT
              contractor_id,
              company_name,
              contact_name,
              email,
              phone,
              specialties,
              is_active
            FROM contractors
            WHERE contractor_id = :contractor_id
        """, {"contractor_id": contractor_id})

        if profile.empty:
            st.warning("Profil entreprise introuvable.")
            return

        p = profile.iloc[0]

        st.markdown("### 🗂️ Profil (session)")
        c1, c2, c3 = st.columns([1.2, 1.2, 1.6])

        with c1:
            st.markdown(f"**Entreprise**  \n{p['company_name']}")
            st.markdown("**Role**")
            st.caption("Entreprise")

        with c2:
            st.markdown(f"**Email**  \n{p['email']}")
            st.markdown(f"**Telephone**  \n{p['phone'] if p['phone'] else '—'}")
            st.markdown(f"**Actif**  \n{'✅ Oui' if p['is_active'] else '❌ Non'}")

        with c3:
            st.markdown(f"**Contact**  \n{p['contact_name'] if p['contact_name'] else '—'}")
            st.markdown(f"**Specialites**  \n{p['specialties'] if p['specialties'] else '—'}")

        st.divider()

    elif role in ("Admin", "Manager"):
        st.info(f"🛠️ **Connecte :** {role} (mode demo)")
        

# Affiche le bandeau
render_profile(role, selected_tenant_id, selected_contractor_id)

# ========================================================
# Filtres principaux (donnees de la DB)
# ========================================================
st.subheader("🖱 Filtre d'affichage des tickets")

buildings = df_query("SELECT building_id, name FROM buildings ORDER BY name;")
categories = df_query("SELECT category_id, name FROM issue_categories ORDER BY category_id;")
statuses = ["Ouvert", "Accepte", "Planifie", "Resolu"]


c1, c2, c3 = st.columns(3)
with c1:
    building_id = st.selectbox(
        "Immeuble",
        options=[None] + buildings["building_id"].tolist(),
        format_func=lambda x: "All" if x is None else buildings.set_index("building_id").loc[x, "name"],
    )

with c2:
    status = st.selectbox("Status", options=["All"] + statuses)

with c3:
    category_id = st.selectbox(
        "Categorie",
        options=[None] + categories["category_id"].tolist(),
        format_func=lambda x: "All" if x is None else categories.set_index("category_id").loc[x, "name"],
    )

# ========================================================
# filtre de periode 
# ticket visible si il est cree dans la periode
# ========================================================
st.subheader("📅 Periode")
default_from = date.today() - timedelta(days=30)
default_to = date.today()

dc1, dc2 = st.columns(2)
with dc1:
    date_from = st.date_input("Date de debut", value=default_from)
with dc2:
    date_to = st.date_input("Date de fin", value=default_to)

# ========================================================
# parametres communs a toutes les requetes
# status: use NULL for "All"
# ========================================================
params = {
    "building_id": building_id,
    "status": None if status == "All" else status,
    "category_id": category_id,
    "date_from": date_from,
    "date_to": date_to,
    "tenant_id": selected_tenant_id,
    "contractor_id": selected_contractor_id,
}

# ========================================================
# Conditions + filtre de visibilite selon le role
# ========================================================
visibility_sql = ""
if role == "Locataire":
    visibility_sql = "AND t.tenant_id = :tenant_id"
if role == "Entreprise":
    visibility_sql = "AND t.assigned_contractor_id = :contractor_id"

# ========================================================
# Statistiques principales (status)
# ========================================================
kpi_sql = f"""
SELECT
    COUNT(*) AS tickets_total,
    COUNT(*) FILTER (WHERE t.status = 'Ouvert')    AS submitted,
    COUNT(*) FILTER (WHERE t.status = 'Accepte')  AS acknowledged,
    COUNT(*) FILTER (WHERE t.status = 'Planifie') AS scheduled,
    COUNT(*) FILTER (WHERE t.status = 'Resolu')   AS resolved
FROM tickets t
JOIN units u ON u.unit_id = t.unit_id
JOIN buildings b ON b.building_id = u.building_id
WHERE
  (:building_id IS NULL OR b.building_id = :building_id)
  AND (:status IS NULL OR t.status = :status)
  AND (:category_id IS NULL OR t.category_id = :category_id)
  AND (t.created_at::date BETWEEN :date_from AND :date_to)
  {visibility_sql}
"""
kpi = df_query(kpi_sql, params).iloc[0].to_dict()

# ========================================================
# Statistiques supplementaires (temps de resolution moyen)
# ========================================================
avg_sql = f"""
SELECT
  ROUND(AVG(EXTRACT(EPOCH FROM (t.resolved_at - t.created_at))) / 3600.0, 1) AS avg_resolution_hours
FROM tickets t
JOIN units u ON u.unit_id = t.unit_id
JOIN buildings b ON b.building_id = u.building_id
WHERE
  t.resolved_at IS NOT NULL
  AND (:building_id IS NULL OR b.building_id = :building_id)
  AND (:category_id IS NULL OR t.category_id = :category_id)
  AND (t.created_at::date BETWEEN :date_from AND :date_to)
  {visibility_sql}
"""
avg_res = df_query(avg_sql, params)
avg_hours = avg_res.iloc[0]["avg_resolution_hours"]

# ========================================================
# Affichage des tickets ouverts depuis plus de 48h et non acceptes
# pour admin et manager
# ========================================================
over48_sql = f"""
SELECT
  COUNT(*) AS open_over_48h
FROM tickets t
JOIN units u ON u.unit_id = t.unit_id
JOIN buildings b ON b.building_id = u.building_id
WHERE
  t.status <> 'Resolu'
  AND t.created_at < NOW() - INTERVAL '48 hours'
  AND (:building_id IS NULL OR b.building_id = :building_id)
  AND (:category_id IS NULL OR t.category_id = :category_id)
  {visibility_sql}
"""
open_over_48h = int(df_query(over48_sql, params).iloc[0]["open_over_48h"])

# ========================================================
# Affichage des statistiques
# ========================================================
kc1, kc2, kc3, kc4, kc5, kc6 = st.columns(6)
kc1.metric("Tickets", int(kpi["tickets_total"]))
kc2.metric("Ouverts", int(kpi["submitted"]))
kc3.metric("Acceptes", int(kpi["acknowledged"]))
kc4.metric("Planifies", int(kpi["scheduled"]))
kc5.metric("Resolus", int(kpi["resolved"]))
kc6.metric("⏱️ Temps de resolution moyen (h)", "—" if pd.isna(avg_hours) else str(avg_hours))

# Alerte tickets +48h
if open_over_48h > 0:
    st.warning(f"⚠️ **Attention:** {open_over_48h} ticket(s) ouvert(s) depuis plus de 48h sans traitement !")
else:
    st.success("✅ Aucun ticket en attente depuis +48h")

st.divider()

# ========================================================
# 3 onglets: Tickets / Interventions / Suivi couts
# ========================================================

tab1, tab2, tab3 = st.tabs(["📋 Tickets", "🛠️ Interventions", "💰 Suivi / couts"])

# ========================================================
# 1 Tableau des tickets (base sur la DB) visible de tous les roles
# ========================================================

with tab1:
    
    st.subheader("📋 Tickets")
    
    tickets_sql = f"""
    SELECT
    t.ticket_id,
    b.name AS building,
    u.unit_number,
    c.name AS category,
    t.title,
    t.severity,
    t.status,
    t.created_at,
    t.updated_at,
    t.resolved_at,
    t.closed_at,
    EXTRACT(EPOCH FROM (NOW() - t.created_at)) / 3600 AS hours_open
    
    FROM tickets AS t
    JOIN units AS u ON u.unit_id = t.unit_id
    JOIN buildings AS b ON b.building_id = u.building_id
    LEFT JOIN issue_categories AS c ON c.category_id = t.category_id
    WHERE
    (:building_id IS NULL OR b.building_id = :building_id)
    AND (:status IS NULL OR t.status = :status)
    AND (:category_id IS NULL OR t.category_id = :category_id)
    AND (t.created_at::date BETWEEN :date_from AND :date_to)
    {visibility_sql}
    ORDER BY t.created_at DESC;
    """
    df = df_query(tickets_sql, params)

    # Ajouter indicateur couleur selon le temps
    def get_status_icon(row):
        if row['status'] == 'Resolu':
            return '✅'  # Resolu = vert
        hours = row['hours_open']
        if hours >= 48:
            return '🔴'  # +48h = rouge
        elif hours >= 24:
            return '🟠'  # +24h = orange
        else:
            return '🟢'  # <24h = vert
    
    df['indicateur'] = df.apply(get_status_icon, axis=1)
    
    # ===== Renommage des colonnes en Francais =====
    df_display = df.rename(columns={
        "indicateur": "",
        "ticket_id": "ID ticket",
        "building": "Immeuble",
        "unit_number": "Appartement",
        "category": "Categorie",
        "title": "Titre",
        "severity": "Gravite",
        "status": "Statut",
        "created_at": "Ouvert le",
        "updated_at": "Mis a jour le",
        "resolved_at": "Resolu le",
        "closed_at": "Cloture le",
    })[["", "ID ticket", "Immeuble", "Appartement", "Categorie", "Titre", "Gravite", "Statut", "Ouvert le", "Mis a jour le", "Resolu le", "Cloture le"]]

    st.dataframe(df_display, use_container_width=True, hide_index=True)


# ========================================================
# 2 Tableau des Interventions (base sur la DB) visible pour entreprises /admin et manager
# ========================================================

with tab2:
    if role not in ("Entreprise", "Admin", "Manager"):
        st.info("Reserve Entreprise / Admin / Manager")
    else:
        st.subheader("🛠️ Interventions (acces + planning)")
        
        # filtre prestataire (Entreprise = impose, Admin/Manager = optionnel)
        # Permet a l'admin/manager de tout voir
        # et si c'est une entreprise ca n'affiche que ses interventions
        contractor_filter = ""
        if role == "Entreprise":
            contractor_filter = "AND t.assigned_contractor_id = :contractor_id"

        interventions_sql = f"""
        SELECT
        t.ticket_id,
        b.name AS immeuble,
        b.address || ', ' || b.postal_code || ' ' || b.city AS adresse,
        u.unit_number AS appartement,
        t.title AS probleme,
        t.status AS statut,

        t.scheduled_start,
        t.scheduled_end,
        t.access_windows,

        te.first_name || ' ' || te.last_name AS locataire,
        te.phone AS tel_locataire,
        te.has_keys,
        te.access_notes

        FROM tickets t
        JOIN units u ON u.unit_id = t.unit_id
        JOIN buildings b ON b.building_id = u.building_id
        LEFT JOIN tenants te ON te.tenant_id = t.tenant_id
        WHERE
        (
            :contractor_id IS NULL
            OR t.assigned_contractor_id = :contractor_id
        )
        {contractor_filter}
        AND (:building_id IS NULL OR b.building_id = :building_id)
        AND (:category_id IS NULL OR t.category_id = :category_id)
        AND (:status IS NULL OR t.status = :status)
        AND (t.created_at::date BETWEEN :date_from AND :date_to)
        ORDER BY COALESCE(t.scheduled_start, t.created_at) DESC;
        """


        df_i = df_query(interventions_sql, params)

        # ===== recuperation des donnees et renommage en Francais =====
        df_i = df_i.rename(columns={
            "ticket_id": "ID",
            "immeuble": "Immeuble",
            "adresse": "Adresse",
            "appartement": "Appartement",
            "probleme": "Probleme",
            "statut": "Statut",
            "scheduled_start": "Debut planifie",
            "scheduled_end": "Fin planifiee",
            "access_windows": "Plages d'acces",
            "locataire": "Locataire",
            "tel_locataire": "Telephone",
            "has_keys": "Cles dispo",
            "access_notes": "Notes d'acces",
        })

        st.dataframe(df_i, use_container_width=True, hide_index=True)


# ========================================================
# 3 Tableau des couts (base sur la DB) visible pour admin et manager
# ========================================================

with tab3:
    if role not in ("Admin", "Manager"):
        st.info("Reserve Admin / Manager")
    else:
        st.subheader("💰 Suivi prestataires / couts")

        costs_sql = """
        SELECT
        t.ticket_id,
        b.name AS immeuble,
        u.unit_number AS appartement,
        t.title,
        t.status,
        co.company_name AS prestataire,

        COALESCE(SUM(l.total_cost), 0) AS cout_main_oeuvre,
        0::numeric AS cout_pieces,
        COALESCE(SUM(l.total_cost), 0) AS cout_total

        FROM tickets t
        JOIN units u ON u.unit_id = t.unit_id
        JOIN buildings b ON b.building_id = u.building_id
        LEFT JOIN contractors co ON co.contractor_id = t.assigned_contractor_id
        LEFT JOIN ticket_labor_costs l ON l.ticket_id = t.ticket_id

        WHERE
        (:building_id IS NULL OR b.building_id = :building_id)
        AND (:status IS NULL OR t.status = :status)
        AND (:category_id IS NULL OR t.category_id = :category_id)
        AND (t.created_at::date BETWEEN :date_from AND :date_to)

        GROUP BY
        t.ticket_id, b.name, u.unit_number, t.title, t.status, co.company_name

        ORDER BY cout_total DESC, t.ticket_id DESC;
        """


        # ===== recuperation des donnees et renommage en Francais =====
        df_c = df_query(costs_sql, params).rename(columns={
            "ticket_id": "ID",
            "immeuble": "Immeuble",
            "appartement": "Appartement",
            "title": "Titre",
            "status": "Statut",
            "prestataire": "Prestataire",
            "cout_main_oeuvre": "Cout main d'oeuvre",
            "cout_pieces": "Cout pieces",
            "cout_total": "Cout total",
        })

        st.dataframe(df_c, use_container_width=True, hide_index=True)



# ============================
# CSV export
# Export des tickets affiches dans l'onglet 1
# ============================
st.subheader("⬇️ Export CSV (tickets affiches)")

cols = [
    "ticket_id", "building", "unit_number", "category",
    "title", "severity", "status",
    "created_at", "updated_at", "resolved_at", "closed_at"
]


df_export = df.copy()

for c in ["created_at", "updated_at", "resolved_at", "closed_at"]:
    if c in df_export.columns:
        df_export[c] = pd.to_datetime(df_export[c], errors="coerce").dt.strftime("%Y-%m-%d %H:%M")

csv_bytes = df_export[cols].to_csv(index=False).encode("utf-8")
st.download_button("Download CSV", data=csv_bytes, file_name="tickets_export.csv", mime="text/csv")