-- 04. La table de faits. Granularité : un article d'une commande.
-- CLUSTER BY range ensemble les lignes proches : une requête filtrée lit moins de données.
-- Pas de partition par date : dans le bac à sable, une partition expire au bout de 60 jours,
-- et nos données datent de 2016 à 2018.
CREATE OR REPLACE TABLE olist_dw.fait_ventes
CLUSTER BY cle_date, cle_vendeur, cle_produit
AS
SELECT
  ROW_NUMBER() OVER (ORDER BY i.order_id, i.order_item_id) AS id_ligne,
  -- Date de l'achat
  EXTRACT(YEAR FROM o.order_purchase_timestamp) * 10000
    + EXTRACT(MONTH FROM o.order_purchase_timestamp) * 100
    + EXTRACT(DAY FROM o.order_purchase_timestamp) AS cle_date,
  dc.cle_client,
  dv.cle_vendeur,
  dp.cle_produit,
  dm.cle_commande,
  i.order_item_id AS numero_article,
  i.price AS prix,
  i.freight_value AS frais_livraison,
  i.price + i.freight_value AS montant_total,
  -- Distance à vol d'oiseau entre le vendeur et le client (formule de haversine, Terre = 6 371 km)
  CAST(ROUND(2 * 6371 * ASIN(LEAST(1, SQRT(
    POW(SIN((dc.latitude - dv.latitude) * ACOS(-1) / 360), 2)
    + COS(dv.latitude * ACOS(-1) / 180) * COS(dc.latitude * ACOS(-1) / 180)
      * POW(SIN((dc.longitude - dv.longitude) * ACOS(-1) / 360), 2)
  ))), 0) AS INT64) AS distance_km
FROM olist_brut.order_items AS i
LEFT JOIN olist_brut.orders AS o ON i.order_id = o.order_id
LEFT JOIN olist_brut.customers AS c ON o.customer_id = c.customer_id
LEFT JOIN olist_dw.dim_client AS dc ON c.customer_unique_id = dc.code_client
LEFT JOIN olist_dw.dim_vendeur AS dv ON i.seller_id = dv.code_vendeur
LEFT JOIN olist_dw.dim_produit AS dp ON i.product_id = dp.code_produit
LEFT JOIN olist_dw.dim_commande AS dm ON i.order_id = dm.code_commande;

-- Clé primaire et clés étrangères. BigQuery ne les contrôle pas (NOT ENFORCED) :
-- elles documentent le modèle et aident l'optimiseur. Le contrôle réel est dans le script 05.
-- Une seule instruction ALTER TABLE : BigQuery refuse trop de modifications rapprochées d'une même table.
ALTER TABLE olist_dw.fait_ventes
  ADD PRIMARY KEY (id_ligne) NOT ENFORCED,
  ADD CONSTRAINT fk_date FOREIGN KEY (cle_date) REFERENCES olist_dw.dim_date (cle_date) NOT ENFORCED,
  ADD CONSTRAINT fk_client FOREIGN KEY (cle_client) REFERENCES olist_dw.dim_client (cle_client) NOT ENFORCED,
  ADD CONSTRAINT fk_vendeur FOREIGN KEY (cle_vendeur) REFERENCES olist_dw.dim_vendeur (cle_vendeur) NOT ENFORCED,
  ADD CONSTRAINT fk_produit FOREIGN KEY (cle_produit) REFERENCES olist_dw.dim_produit (cle_produit) NOT ENFORCED,
  ADD CONSTRAINT fk_commande FOREIGN KEY (cle_commande) REFERENCES olist_dw.dim_commande (cle_commande) NOT ENFORCED;
