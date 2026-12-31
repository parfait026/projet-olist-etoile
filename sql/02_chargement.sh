#!/bin/bash
# 02. Chargement des neuf fichiers CSV dans BigQuery, depuis Cloud Shell.
# Pas de clé ni de mot de passe : Cloud Shell utilise le compte Google déjà connecté.
# Utilisation : bash 02_chargement.sh
# On peut le relancer sans risque : les tables brutes sont recréées vides au début.
set -euo pipefail

PROJET="entrepot-ventes"
SOURCE="https://huggingface.co/datasets/bulutttt/olist-raw-data/resolve/main"
ICI="$(cd "$(dirname "$0")" && pwd)"
DONNEES="$HOME/donnees_olist"
mkdir -p "$DONNEES"

echo "Création des zones et des tables vides..."
bq --project_id="$PROJET" query --use_legacy_sql=false < "$ICI/01_creation.sql" > /dev/null

charger() {   # $1 = fichier CSV, $2 = table
  if [ ! -s "$DONNEES/$1" ]; then
    echo "Téléchargement de $1..."
    curl -fL --retry 3 -sS -o "$DONNEES/$1.tmp" "$SOURCE/$1"
    mv "$DONNEES/$1.tmp" "$DONNEES/$1"
  fi
  echo "Chargement de $2..."
  # allow_quoted_newlines : certains commentaires clients contiennent des retours à la ligne.
  bq --project_id="$PROJET" load --source_format=CSV --skip_leading_rows=1 \
    --allow_quoted_newlines "olist_brut.$2" "$DONNEES/$1"
}

charger olist_orders_dataset.csv               orders
charger olist_order_items_dataset.csv          order_items
charger olist_order_payments_dataset.csv       order_payments
charger olist_order_reviews_dataset.csv        order_reviews
charger olist_customers_dataset.csv            customers
charger olist_sellers_dataset.csv              sellers
charger olist_products_dataset.csv             products
charger olist_geolocation_dataset.csv          geolocation
charger product_category_name_translation.csv  category_translation

echo "Contrôle : nombre de lignes par table"
bq --project_id="$PROJET" query --use_legacy_sql=false "
  SELECT 'orders' AS nom_table, COUNT(*) AS lignes FROM olist_brut.orders
  UNION ALL SELECT 'order_items' AS nom_table, COUNT(*) AS lignes FROM olist_brut.order_items
  UNION ALL SELECT 'order_payments' AS nom_table, COUNT(*) AS lignes FROM olist_brut.order_payments
  UNION ALL SELECT 'order_reviews' AS nom_table, COUNT(*) AS lignes FROM olist_brut.order_reviews
  UNION ALL SELECT 'customers' AS nom_table, COUNT(*) AS lignes FROM olist_brut.customers
  UNION ALL SELECT 'sellers' AS nom_table, COUNT(*) AS lignes FROM olist_brut.sellers
  UNION ALL SELECT 'products' AS nom_table, COUNT(*) AS lignes FROM olist_brut.products
  UNION ALL SELECT 'geolocation' AS nom_table, COUNT(*) AS lignes FROM olist_brut.geolocation
  UNION ALL SELECT 'category_translation' AS nom_table, COUNT(*) AS lignes FROM olist_brut.category_translation
  ORDER BY nom_table"

echo "Terminé : les neuf fichiers sont dans olist_brut."
