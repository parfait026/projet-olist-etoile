-- 01. Création des deux zones et des neuf tables brutes.
-- olist_brut : les neuf fichiers Olist, copiés sans rien changer.
-- olist_dw   : le modèle en étoile, seule zone lue par le tableau de bord.
-- Sans région imposée : les zones se créent dans la région par défaut du projet.
CREATE SCHEMA IF NOT EXISTS olist_brut;
CREATE SCHEMA IF NOT EXISTS olist_dw;

-- Une commande par ligne.
CREATE OR REPLACE TABLE olist_brut.orders (
  order_id STRING,
  customer_id STRING,
  order_status STRING,
  order_purchase_timestamp DATETIME,
  order_approved_at DATETIME,
  order_delivered_carrier_date DATETIME,
  order_delivered_customer_date DATETIME,
  order_estimated_delivery_date DATETIME
);

-- Un article commandé par ligne : c'est la granularité de la table de faits.
CREATE OR REPLACE TABLE olist_brut.order_items (
  order_id STRING,
  order_item_id INT64,
  product_id STRING,
  seller_id STRING,
  shipping_limit_date DATETIME,
  price NUMERIC,
  freight_value NUMERIC
);

-- Un paiement par ligne (une commande peut en avoir plusieurs).
CREATE OR REPLACE TABLE olist_brut.order_payments (
  order_id STRING,
  payment_sequential INT64,
  payment_type STRING,
  payment_installments INT64,
  payment_value NUMERIC
);

-- Un avis par ligne (note de 1 à 5).
CREATE OR REPLACE TABLE olist_brut.order_reviews (
  review_id STRING,
  order_id STRING,
  review_score INT64,
  review_comment_title STRING,
  review_comment_message STRING,
  review_creation_date DATETIME,
  review_answer_timestamp DATETIME
);

-- customer_id change à chaque commande ; customer_unique_id désigne la personne.
CREATE OR REPLACE TABLE olist_brut.customers (
  customer_id STRING,
  customer_unique_id STRING,
  customer_zip_code_prefix STRING,
  customer_city STRING,
  customer_state STRING
);

CREATE OR REPLACE TABLE olist_brut.sellers (
  seller_id STRING,
  seller_zip_code_prefix STRING,
  seller_city STRING,
  seller_state STRING
);

-- « lenght » : la faute de frappe vient du fichier d'origine.
CREATE OR REPLACE TABLE olist_brut.products (
  product_id STRING,
  product_category_name STRING,
  product_name_lenght INT64,
  product_description_lenght INT64,
  product_photos_qty INT64,
  product_weight_g INT64,
  product_length_cm INT64,
  product_height_cm INT64,
  product_width_cm INT64
);

-- Plusieurs points GPS par code postal.
CREATE OR REPLACE TABLE olist_brut.geolocation (
  geolocation_zip_code_prefix STRING,
  geolocation_lat FLOAT64,
  geolocation_lng FLOAT64,
  geolocation_city STRING,
  geolocation_state STRING
);

CREATE OR REPLACE TABLE olist_brut.category_translation (
  product_category_name STRING,
  product_category_name_english STRING
);
