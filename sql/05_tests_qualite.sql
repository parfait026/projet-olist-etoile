-- 05. Tests de qualité. Chaque test compte des anomalies : 0 attendu partout.
WITH tests AS (
  SELECT 1 AS numero, 'Chargement : les huit fichiers stables ont le bon nombre de lignes' AS test,
    ABS((SELECT COUNT(*) FROM olist_brut.orders) - 99441)
    + ABS((SELECT COUNT(*) FROM olist_brut.order_items) - 112650)
    + ABS((SELECT COUNT(*) FROM olist_brut.order_payments) - 103886)
    + ABS((SELECT COUNT(*) FROM olist_brut.customers) - 99441)
    + ABS((SELECT COUNT(*) FROM olist_brut.sellers) - 3095)
    + ABS((SELECT COUNT(*) FROM olist_brut.products) - 32951)
    + ABS((SELECT COUNT(*) FROM olist_brut.geolocation) - 1000163)
    + ABS((SELECT COUNT(*) FROM olist_brut.category_translation) - 71) AS anomalies
  UNION ALL
  -- Olist a publié deux versions du fichier des avis : 99 224 ou 100 000 lignes.
  SELECT 2, 'Chargement : le fichier des avis est complet (99 224 ou 100 000 lignes)',
    IF(COUNT(*) IN (99224, 100000), 0, 1) FROM olist_brut.order_reviews
  UNION ALL
  SELECT 3, 'Aucune ligne perdue ni répétée : autant de faits que d\'articles commandés',
    ABS((SELECT COUNT(*) FROM olist_dw.fait_ventes) - (SELECT COUNT(*) FROM olist_brut.order_items))
  UNION ALL
  SELECT 4, 'Aucun montant perdu : prix + livraison identiques au centime près',
    IF((SELECT SUM(montant_total) FROM olist_dw.fait_ventes)
      = (SELECT SUM(price + freight_value) FROM olist_brut.order_items), 0, 1)
  UNION ALL
  SELECT 5, 'Clé unique : une commande et un numéro d\'article par ligne de faits',
    COUNT(*) FROM (
      SELECT cle_commande, numero_article FROM olist_dw.fait_ventes
      GROUP BY cle_commande, numero_article HAVING COUNT(*) > 1)
  UNION ALL
  SELECT 6, 'Clés uniques : les cinq dimensions',
    (SELECT COUNT(*) - COUNT(DISTINCT date_jour) FROM olist_dw.dim_date)
    + (SELECT COUNT(*) - COUNT(DISTINCT code_client) FROM olist_dw.dim_client)
    + (SELECT COUNT(*) - COUNT(DISTINCT code_vendeur) FROM olist_dw.dim_vendeur)
    + (SELECT COUNT(*) - COUNT(DISTINCT code_produit) FROM olist_dw.dim_produit)
    + (SELECT COUNT(*) - COUNT(DISTINCT code_commande) FROM olist_dw.dim_commande)
  UNION ALL
  SELECT 7, 'Clés étrangères : chaque ligne trouve sa date, son client, son vendeur, son produit, sa commande',
    COUNT(*) FROM olist_dw.fait_ventes AS f
    LEFT JOIN olist_dw.dim_date AS d ON f.cle_date = d.cle_date
    LEFT JOIN olist_dw.dim_client AS c ON f.cle_client = c.cle_client
    LEFT JOIN olist_dw.dim_vendeur AS v ON f.cle_vendeur = v.cle_vendeur
    LEFT JOIN olist_dw.dim_produit AS p ON f.cle_produit = p.cle_produit
    LEFT JOIN olist_dw.dim_commande AS m ON f.cle_commande = m.cle_commande
    WHERE d.cle_date IS NULL OR c.cle_client IS NULL OR v.cle_vendeur IS NULL
      OR p.cle_produit IS NULL OR m.cle_commande IS NULL
  UNION ALL
  SELECT 8, 'Prix strictement positif et frais de livraison jamais négatifs',
    COUNT(*) FROM olist_dw.fait_ventes WHERE prix <= 0 OR frais_livraison < 0
  UNION ALL
  SELECT 9, 'Notes comprises entre 1 et 5',
    COUNT(*) FROM olist_dw.dim_commande WHERE note IS NOT NULL AND note NOT BETWEEN 1 AND 5
  UNION ALL
  SELECT 10, 'Aucune commande livrée avant d\'avoir été achetée',
    COUNT(*) FROM olist_dw.dim_commande WHERE delai_livraison_jours < 0
  UNION ALL
  SELECT 11, 'Tous les produits ont une catégorie, tous les statuts et tous les États sont reconnus',
    (SELECT COUNT(*) FROM olist_dw.dim_produit WHERE categorie IS NULL)
    + (SELECT COUNT(*) FROM olist_dw.dim_commande WHERE statut = 'À classer')
    + (SELECT COUNT(*) FROM olist_dw.dim_client WHERE nom_etat IS NULL)
    + (SELECT COUNT(*) FROM olist_dw.dim_vendeur WHERE nom_etat IS NULL)
  UNION ALL
  SELECT 12, 'Une commande = un seul client et une seule date d\'achat',
    COUNT(*) FROM (
      SELECT cle_commande FROM olist_dw.fait_ventes GROUP BY cle_commande
      HAVING COUNT(DISTINCT cle_client) > 1 OR COUNT(DISTINCT cle_date) > 1)
)
SELECT numero, test, anomalies, IF(anomalies = 0, 'OK', 'ÉCHEC') AS resultat
FROM tests
ORDER BY numero;
