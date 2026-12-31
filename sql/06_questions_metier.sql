-- 06. Huit questions métier, chacune en une seule requête sur l'étoile.
-- Montants en reais brésiliens (R$). Chiffre d'affaires = prix des articles, sans la livraison,
-- hors commandes annulées ou indisponibles.
-- Retard = commande livrée un jour postérieur au jour promis au client.

-- Q1. Comment le chiffre d'affaires évolue-t-il, mois par mois ?
-- De janvier 2017 à août 2018 : avant et après, le fichier est presque vide.
SELECT
  d.annee_mois,
  ROUND(SUM(f.prix), 0) AS chiffre_affaires,
  COUNT(DISTINCT f.cle_commande) AS commandes,
  ROUND(SUM(f.prix) / COUNT(DISTINCT f.cle_commande), 2) AS panier_moyen
FROM olist_dw.fait_ventes AS f
JOIN olist_dw.dim_date AS d ON f.cle_date = d.cle_date
JOIN olist_dw.dim_commande AS m ON f.cle_commande = m.cle_commande
WHERE m.est_vente_valide AND d.annee_mois BETWEEN '2017-01' AND '2018-08'
GROUP BY d.annee_mois
ORDER BY d.annee_mois;

-- Q2. Quelles sont les 10 catégories de produits qui rapportent le plus ?
SELECT
  p.categorie,
  ROUND(SUM(f.prix), 0) AS chiffre_affaires,
  COUNT(*) AS articles_vendus,
  ROUND(AVG(f.prix), 2) AS prix_moyen
FROM olist_dw.fait_ventes AS f
JOIN olist_dw.dim_produit AS p ON f.cle_produit = p.cle_produit
JOIN olist_dw.dim_commande AS m ON f.cle_commande = m.cle_commande
WHERE m.est_vente_valide
GROUP BY p.categorie
ORDER BY chiffre_affaires DESC
LIMIT 10;

-- Q3. Quels États achètent le plus, et combien y coûte la livraison ?
SELECT
  c.code_etat,
  c.nom_etat,
  ROUND(SUM(f.prix), 0) AS chiffre_affaires,
  ROUND(100 * SUM(f.prix) / SUM(SUM(f.prix)) OVER (), 1) AS part_pct,
  COUNT(DISTINCT f.cle_client) AS clients,
  ROUND(100 * SUM(f.frais_livraison) / SUM(f.prix), 1) AS livraison_pct_du_prix
FROM olist_dw.fait_ventes AS f
JOIN olist_dw.dim_client AS c ON f.cle_client = c.cle_client
JOIN olist_dw.dim_commande AS m ON f.cle_commande = m.cle_commande
WHERE m.est_vente_valide
GROUP BY c.code_etat, c.nom_etat
ORDER BY chiffre_affaires DESC
LIMIT 10;

-- Q4. Quelle part des commandes livrées arrive en retard, selon le mois d'achat ?
SELECT
  d.annee_mois,
  COUNT(DISTINCT f.cle_commande) AS commandes_livrees,
  COUNT(DISTINCT IF(m.retard_jours > 0, f.cle_commande, NULL)) AS commandes_en_retard,
  ROUND(100 * COUNT(DISTINCT IF(m.retard_jours > 0, f.cle_commande, NULL))
    / COUNT(DISTINCT f.cle_commande), 1) AS taux_retard_pct
FROM olist_dw.fait_ventes AS f
JOIN olist_dw.dim_date AS d ON f.cle_date = d.cle_date
JOIN olist_dw.dim_commande AS m ON f.cle_commande = m.cle_commande
WHERE m.date_livraison IS NOT NULL AND d.annee_mois BETWEEN '2017-01' AND '2018-08'
GROUP BY d.annee_mois
ORDER BY d.annee_mois;

-- Q5. Dans quels États les clients attendent-ils le plus, et est-ce lié à la distance ?
-- On ramène d'abord à une ligne par commande, pour ne pas compter deux fois une même livraison.
WITH livraisons AS (
  SELECT
    f.cle_commande,
    c.nom_etat,
    m.delai_livraison_jours,
    m.retard_jours,
    AVG(f.distance_km) AS distance_km
  FROM olist_dw.fait_ventes AS f
  JOIN olist_dw.dim_client AS c ON f.cle_client = c.cle_client
  JOIN olist_dw.dim_commande AS m ON f.cle_commande = m.cle_commande
  WHERE m.date_livraison IS NOT NULL
  GROUP BY f.cle_commande, c.nom_etat, m.delai_livraison_jours, m.retard_jours
)
SELECT
  nom_etat,
  COUNT(*) AS commandes_livrees,
  ROUND(AVG(delai_livraison_jours), 1) AS delai_moyen_jours,
  ROUND(100 * COUNTIF(retard_jours > 0) / COUNT(*), 1) AS taux_retard_pct,
  ROUND(AVG(distance_km), 0) AS distance_moyenne_km
FROM livraisons
GROUP BY nom_etat
ORDER BY delai_moyen_jours DESC;

-- Q6. Un retard fait-il baisser la satisfaction des clients ?
WITH commandes AS (
  SELECT DISTINCT f.cle_commande, m.tranche_retard, m.note
  FROM olist_dw.fait_ventes AS f
  JOIN olist_dw.dim_commande AS m ON f.cle_commande = m.cle_commande
  WHERE m.note IS NOT NULL
)
SELECT
  tranche_retard,
  COUNT(*) AS commandes_notees,
  ROUND(AVG(note), 2) AS note_moyenne,
  ROUND(100 * COUNTIF(note <= 2) / COUNT(*), 1) AS clients_mecontents_pct
FROM commandes
GROUP BY tranche_retard
ORDER BY note_moyenne DESC;

-- Q7. Le chiffre d'affaires dépend-il d'une poignée de vendeurs ?
-- Vendeurs répartis en dix groupes égaux, du plus gros au plus petit.
WITH ca_vendeur AS (
  SELECT f.cle_vendeur, SUM(f.prix) AS chiffre_affaires
  FROM olist_dw.fait_ventes AS f
  JOIN olist_dw.dim_commande AS m ON f.cle_commande = m.cle_commande
  WHERE m.est_vente_valide
  GROUP BY f.cle_vendeur
),
groupes AS (
  SELECT
    chiffre_affaires,
    NTILE(10) OVER (ORDER BY chiffre_affaires DESC, cle_vendeur) AS groupe
  FROM ca_vendeur
)
SELECT
  groupe,
  COUNT(*) AS vendeurs,
  ROUND(SUM(chiffre_affaires), 0) AS chiffre_affaires,
  ROUND(100 * SUM(chiffre_affaires) / SUM(SUM(chiffre_affaires)) OVER (), 1) AS part_pct
FROM groupes
GROUP BY groupe
ORDER BY groupe;

-- Q8. Quels vendeurs faut-il accompagner en priorité ?
-- Au moins 50 commandes livrées et notées, classés de la plus mauvaise note à la meilleure.
WITH commandes AS (
  SELECT
    f.cle_vendeur, f.cle_commande, m.note, m.retard_jours,
    SUM(f.prix) AS chiffre_affaires
  FROM olist_dw.fait_ventes AS f
  JOIN olist_dw.dim_commande AS m ON f.cle_commande = m.cle_commande
  WHERE m.date_livraison IS NOT NULL AND m.note IS NOT NULL
  GROUP BY f.cle_vendeur, f.cle_commande, m.note, m.retard_jours
)
SELECT
  v.code_vendeur,
  v.ville,
  v.code_etat,
  COUNT(*) AS commandes,
  ROUND(AVG(c.note), 2) AS note_moyenne,
  ROUND(100 * COUNTIF(c.retard_jours > 0) / COUNT(*), 1) AS taux_retard_pct,
  ROUND(SUM(c.chiffre_affaires), 0) AS chiffre_affaires
FROM commandes AS c
JOIN olist_dw.dim_vendeur AS v ON c.cle_vendeur = v.cle_vendeur
GROUP BY v.code_vendeur, v.ville, v.code_etat
HAVING COUNT(*) >= 50
ORDER BY note_moyenne, commandes DESC
LIMIT 15;
