-- 03. Les cinq dimensions.
-- On écrit CREATE OR REPLACE TABLE ... AS SELECT : la même instruction crée et remplit la table.
-- (Le bac à sable gratuit de BigQuery n'accepte pas INSERT.)
-- La table de faits est supprimée d'abord, car ses clés pointent vers les dimensions.
DROP TABLE IF EXISTS olist_dw.fait_ventes;

-- Un seul point GPS par code postal : la moyenne des points situés au Brésil.
CREATE OR REPLACE TABLE olist_brut.codes_postaux AS
SELECT
  geolocation_zip_code_prefix AS code_postal,
  AVG(geolocation_lat) AS latitude,
  AVG(geolocation_lng) AS longitude
FROM olist_brut.geolocation
WHERE geolocation_lat BETWEEN -34 AND 6 AND geolocation_lng BETWEEN -74 AND -34
GROUP BY geolocation_zip_code_prefix;

-- Les 27 États du Brésil et leur région.
CREATE OR REPLACE TABLE olist_brut.etats AS
SELECT * FROM UNNEST([
  STRUCT('AC' AS code_etat, 'Acre' AS nom_etat, 'Nord' AS region),
  ('AL', 'Alagoas', 'Nord-Est'), ('AM', 'Amazonas', 'Nord'), ('AP', 'Amapá', 'Nord'),
  ('BA', 'Bahia', 'Nord-Est'), ('CE', 'Ceará', 'Nord-Est'), ('DF', 'District fédéral', 'Centre-Ouest'),
  ('ES', 'Espírito Santo', 'Sud-Est'), ('GO', 'Goiás', 'Centre-Ouest'), ('MA', 'Maranhão', 'Nord-Est'),
  ('MG', 'Minas Gerais', 'Sud-Est'), ('MS', 'Mato Grosso do Sul', 'Centre-Ouest'),
  ('MT', 'Mato Grosso', 'Centre-Ouest'), ('PA', 'Pará', 'Nord'), ('PB', 'Paraíba', 'Nord-Est'),
  ('PE', 'Pernambouc', 'Nord-Est'), ('PI', 'Piauí', 'Nord-Est'), ('PR', 'Paraná', 'Sud'),
  ('RJ', 'Rio de Janeiro', 'Sud-Est'), ('RN', 'Rio Grande do Norte', 'Nord-Est'),
  ('RO', 'Rondônia', 'Nord'), ('RR', 'Roraima', 'Nord'), ('RS', 'Rio Grande do Sul', 'Sud'),
  ('SC', 'Santa Catarina', 'Sud'), ('SE', 'Sergipe', 'Nord-Est'), ('SP', 'São Paulo', 'Sud-Est'),
  ('TO', 'Tocantins', 'Nord')
]);

-- Les 73 catégories, traduites en français. Le fichier d'Olist ne les traduit qu'en anglais,
-- et il en oublie deux (pc_gamer et portateis_cozinha_e_preparadores_de_alimentos).
CREATE OR REPLACE TABLE olist_brut.categories AS
SELECT * FROM UNNEST([
  STRUCT('beleza_saude' AS nom_origine, 'Beauté et santé' AS nom_francais),
  ('informatica_acessorios', 'Accessoires informatiques'),
  ('automotivo', 'Automobile'),
  ('cama_mesa_banho', 'Linge de maison'),
  ('moveis_decoracao', 'Meubles et décoration'),
  ('esporte_lazer', 'Sport et loisirs'),
  ('perfumaria', 'Parfumerie'),
  ('utilidades_domesticas', 'Articles ménagers'),
  ('telefonia', 'Téléphonie'),
  ('relogios_presentes', 'Montres et cadeaux'),
  ('alimentos_bebidas', 'Aliments et boissons'),
  ('bebes', 'Bébé'),
  ('papelaria', 'Papeterie'),
  ('tablets_impressao_imagem', 'Tablettes et impression'),
  ('brinquedos', 'Jouets'),
  ('telefonia_fixa', 'Téléphonie fixe'),
  ('ferramentas_jardim', 'Outils de jardin'),
  ('fashion_bolsas_e_acessorios', 'Sacs et accessoires'),
  ('eletroportateis', 'Petit électroménager'),
  ('consoles_games', 'Consoles et jeux vidéo'),
  ('audio', 'Audio'),
  ('fashion_calcados', 'Chaussures'),
  ('cool_stuff', 'Gadgets et nouveautés'),
  ('malas_acessorios', 'Bagages'),
  ('climatizacao', 'Climatisation'),
  ('construcao_ferramentas_construcao', 'Outils de construction'),
  ('moveis_cozinha_area_de_servico_jantar_e_jardim', 'Meubles de cuisine et jardin'),
  ('construcao_ferramentas_jardim', 'Outillage de jardin'),
  ('fashion_roupa_masculina', 'Vêtements homme'),
  ('pet_shop', 'Animalerie'),
  ('moveis_escritorio', 'Meubles de bureau'),
  ('market_place', 'Place de marché'),
  ('eletronicos', 'Électronique'),
  ('eletrodomesticos', 'Électroménager'),
  ('artigos_de_festas', 'Articles de fête'),
  ('casa_conforto', 'Confort de la maison'),
  ('construcao_ferramentas_ferramentas', 'Outils à main'),
  ('agro_industria_e_comercio', 'Agriculture et commerce'),
  ('moveis_colchao_e_estofado', 'Matelas et canapés'),
  ('livros_tecnicos', 'Livres techniques'),
  ('casa_construcao', 'Construction de la maison'),
  ('instrumentos_musicais', 'Instruments de musique'),
  ('moveis_sala', 'Meubles de salon'),
  ('construcao_ferramentas_iluminacao', 'Éclairage'),
  ('industria_comercio_e_negocios', 'Industrie et affaires'),
  ('alimentos', 'Aliments'),
  ('artes', 'Art'),
  ('moveis_quarto', 'Meubles de chambre'),
  ('livros_interesse_geral', 'Livres grand public'),
  ('construcao_ferramentas_seguranca', 'Sécurité et chantier'),
  ('fashion_underwear_e_moda_praia', 'Sous-vêtements et bain'),
  ('fashion_esporte', 'Vêtements de sport'),
  ('sinalizacao_e_seguranca', 'Signalisation et sécurité'),
  ('pcs', 'Ordinateurs'),
  ('artigos_de_natal', 'Articles de Noël'),
  ('fashion_roupa_feminina', 'Vêtements femme'),
  ('eletrodomesticos_2', 'Électroménager 2'),
  ('livros_importados', 'Livres importés'),
  ('bebidas', 'Boissons'),
  ('cine_foto', 'Cinéma et photo'),
  ('la_cuisine', 'La cuisine'),
  ('musica', 'Musique'),
  ('casa_conforto_2', 'Confort de la maison 2'),
  ('portateis_casa_forno_e_cafe', 'Fours et cafetières'),
  ('cds_dvds_musicais', 'CD et DVD musicaux'),
  ('dvds_blu_ray', 'DVD et Blu-ray'),
  ('flores', 'Fleurs'),
  ('artes_e_artesanato', 'Art et artisanat'),
  ('fraldas_higiene', 'Couches et hygiène'),
  ('fashion_roupa_infanto_juvenil', 'Vêtements enfant'),
  ('seguros_e_servicos', 'Assurances et services'),
  ('pc_gamer', 'PC gamer'),
  ('portateis_cozinha_e_preparadores_de_alimentos', 'Robots de cuisine')
]);

-- Quand ? Un jour par ligne, de 2016 à 2018, y compris les jours sans commande.
CREATE OR REPLACE TABLE olist_dw.dim_date AS
SELECT
  EXTRACT(YEAR FROM j) * 10000 + EXTRACT(MONTH FROM j) * 100 + EXTRACT(DAY FROM j) AS cle_date,
  j AS date_jour,
  EXTRACT(YEAR FROM j) AS annee,
  EXTRACT(QUARTER FROM j) AS trimestre,
  EXTRACT(MONTH FROM j) AS mois,
  CASE EXTRACT(MONTH FROM j)
    WHEN 1 THEN 'janvier' WHEN 2 THEN 'février' WHEN 3 THEN 'mars'
    WHEN 4 THEN 'avril' WHEN 5 THEN 'mai' WHEN 6 THEN 'juin'
    WHEN 7 THEN 'juillet' WHEN 8 THEN 'août' WHEN 9 THEN 'septembre'
    WHEN 10 THEN 'octobre' WHEN 11 THEN 'novembre' ELSE 'décembre'
  END AS nom_mois,
  FORMAT_DATE('%Y-%m', j) AS annee_mois,
  -- 1 = lundi ... 7 = dimanche (le 1er janvier 2001 était un lundi)
  MOD(DATE_DIFF(j, DATE '2001-01-01', DAY), 7) + 1 AS numero_jour,
  CASE MOD(DATE_DIFF(j, DATE '2001-01-01', DAY), 7) + 1
    WHEN 1 THEN 'lundi' WHEN 2 THEN 'mardi' WHEN 3 THEN 'mercredi'
    WHEN 4 THEN 'jeudi' WHEN 5 THEN 'vendredi' WHEN 6 THEN 'samedi'
    ELSE 'dimanche'
  END AS nom_jour
FROM UNNEST(GENERATE_DATE_ARRAY(DATE '2016-01-01', DATE '2018-12-31')) AS j;

-- Qui achète ? Une personne par ligne (customer_unique_id), avec sa dernière adresse connue.
CREATE OR REPLACE TABLE olist_dw.dim_client AS
WITH adresses AS (
  SELECT
    c.customer_unique_id,
    c.customer_zip_code_prefix,
    c.customer_city,
    c.customer_state,
    ROW_NUMBER() OVER (
      PARTITION BY c.customer_unique_id
      ORDER BY o.order_purchase_timestamp DESC, o.order_id
    ) AS rang
  FROM olist_brut.customers AS c
  JOIN olist_brut.orders AS o ON c.customer_id = o.customer_id
)
SELECT
  ROW_NUMBER() OVER (ORDER BY a.customer_unique_id) AS cle_client,
  a.customer_unique_id AS code_client,
  a.customer_city AS ville,
  a.customer_state AS code_etat,
  e.nom_etat,
  e.region,
  g.latitude,
  g.longitude
FROM adresses AS a
LEFT JOIN olist_brut.etats AS e ON a.customer_state = e.code_etat
LEFT JOIN olist_brut.codes_postaux AS g ON a.customer_zip_code_prefix = g.code_postal
WHERE a.rang = 1;

-- Qui vend ? Un commerçant par ligne. Olist ne donne pas son nom, seulement un code.
CREATE OR REPLACE TABLE olist_dw.dim_vendeur AS
SELECT
  ROW_NUMBER() OVER (ORDER BY s.seller_id) AS cle_vendeur,
  s.seller_id AS code_vendeur,
  s.seller_city AS ville,
  s.seller_state AS code_etat,
  e.nom_etat,
  e.region,
  g.latitude,
  g.longitude
FROM olist_brut.sellers AS s
LEFT JOIN olist_brut.etats AS e ON s.seller_state = e.code_etat
LEFT JOIN olist_brut.codes_postaux AS g ON s.seller_zip_code_prefix = g.code_postal;

-- Quoi ? Un produit par ligne. Olist donne la catégorie, pas le nom du produit.
CREATE OR REPLACE TABLE olist_dw.dim_produit AS
SELECT
  ROW_NUMBER() OVER (ORDER BY p.product_id) AS cle_produit,
  p.product_id AS code_produit,
  -- Olist n'a pas renseigné la catégorie de 610 produits.
  IF(p.product_category_name IS NULL, 'Sans catégorie', k.nom_francais) AS categorie,
  COALESCE(t.product_category_name_english, p.product_category_name, 'uncategorized') AS categorie_anglais,
  p.product_weight_g AS poids_g,
  p.product_photos_qty AS nombre_photos
FROM olist_brut.products AS p
LEFT JOIN olist_brut.category_translation AS t
  ON p.product_category_name = t.product_category_name
LEFT JOIN olist_brut.categories AS k ON p.product_category_name = k.nom_origine;

-- Dans quelle commande ? Une commande par ligne : statut, livraison, avis, paiement.
-- Ces informations valent pour toute la commande. Les répéter sur chaque article
-- compterait plusieurs fois le même retard ou la même note.
CREATE OR REPLACE TABLE olist_dw.dim_commande AS
WITH avis AS (
  -- Quelques commandes ont plusieurs avis : on garde le dernier.
  SELECT
    order_id,
    review_score,
    ROW_NUMBER() OVER (
      PARTITION BY order_id ORDER BY review_answer_timestamp DESC, review_id
    ) AS rang
  FROM olist_brut.order_reviews
),
paiements AS (
  -- Mode de paiement principal : celui du plus gros montant.
  SELECT
    order_id,
    payment_type,
    payment_installments,
    ROW_NUMBER() OVER (
      PARTITION BY order_id ORDER BY payment_value DESC, payment_sequential
    ) AS rang
  FROM olist_brut.order_payments
)
SELECT
  ROW_NUMBER() OVER (ORDER BY o.order_id) AS cle_commande,
  o.order_id AS code_commande,
  CASE o.order_status
    WHEN 'delivered' THEN 'Livrée' WHEN 'shipped' THEN 'Expédiée'
    WHEN 'canceled' THEN 'Annulée' WHEN 'unavailable' THEN 'Indisponible'
    WHEN 'invoiced' THEN 'Facturée' WHEN 'processing' THEN 'En préparation'
    WHEN 'created' THEN 'Créée' WHEN 'approved' THEN 'Approuvée'
    ELSE 'À classer'
  END AS statut,
  -- Une vente compte dans le chiffre d'affaires sauf si elle est annulée ou indisponible.
  o.order_status NOT IN ('canceled', 'unavailable') AS est_vente_valide,
  l.date_livraison,
  l.date_prevue,
  DATE_DIFF(l.date_livraison, DATE(o.order_purchase_timestamp), DAY) AS delai_livraison_jours,
  -- Négatif = livrée en avance. Vide = pas (encore) livrée.
  DATE_DIFF(l.date_livraison, l.date_prevue, DAY) AS retard_jours,
  CASE
    WHEN l.date_livraison IS NULL THEN 'Non livrée'
    WHEN l.date_livraison <= l.date_prevue THEN 'À l\'heure'
    WHEN DATE_DIFF(l.date_livraison, l.date_prevue, DAY) <= 7 THEN 'Retard de 1 à 7 jours'
    ELSE 'Retard de plus de 7 jours'
  END AS tranche_retard,
  a.review_score AS note,
  CASE p.payment_type
    WHEN 'credit_card' THEN 'Carte de crédit' WHEN 'boleto' THEN 'Boleto'
    WHEN 'voucher' THEN 'Bon d\'achat' WHEN 'debit_card' THEN 'Carte de débit'
    ELSE 'Non précisé'
  END AS mode_paiement,
  p.payment_installments AS nombre_mensualites
FROM olist_brut.orders AS o
LEFT JOIN (
  SELECT
    order_id,
    IF(order_status = 'delivered', DATE(order_delivered_customer_date), NULL) AS date_livraison,
    DATE(order_estimated_delivery_date) AS date_prevue
  FROM olist_brut.orders
) AS l ON o.order_id = l.order_id
LEFT JOIN avis AS a ON o.order_id = a.order_id AND a.rang = 1
LEFT JOIN paiements AS p ON o.order_id = p.order_id AND p.rang = 1;

-- Clés primaires des dimensions (déclarées, mais non contrôlées par BigQuery : voir le script 05).
ALTER TABLE olist_dw.dim_date ADD PRIMARY KEY (cle_date) NOT ENFORCED;
ALTER TABLE olist_dw.dim_client ADD PRIMARY KEY (cle_client) NOT ENFORCED;
ALTER TABLE olist_dw.dim_vendeur ADD PRIMARY KEY (cle_vendeur) NOT ENFORCED;
ALTER TABLE olist_dw.dim_produit ADD PRIMARY KEY (cle_produit) NOT ENFORCED;
ALTER TABLE olist_dw.dim_commande ADD PRIMARY KEY (cle_commande) NOT ENFORCED;
