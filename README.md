# L'entrepôt qui fait parler les ventes : Olist en étoile

Projet final du cours Big Data et Cloud Computing, sujet 9.

Olist relie des petits commerçants brésiliens aux grandes places de marché. Ses données arrivent en neuf fichiers CSV. Ce projet les range dans un entrepôt BigQuery en étoile, puis répond à huit questions métier dans Power BI.

## Le modèle

![Modèle en étoile](modele/modele_en_etoile.png)

Une ligne de `fait_ventes` est **un article d'une commande** (112 650 lignes). Autour, cinq dimensions : date d'achat, client, vendeur, produit et commande.

## L'architecture

```mermaid
flowchart LR
  A[9 fichiers CSV Olist] -->|02_chargement.sh| B[(BigQuery : olist_brut)]
  B -->|scripts 03 et 04| C[(BigQuery : olist_dw, l'étoile)]
  C -->|script 05| D[12 tests]
  C --> E[Power BI, 5 pages]
```

## Structure du dépôt

| Dossier | Contenu |
|---|---|
| `modele/` | Schéma de l'étoile (Looping) et son script |
| `sql/` | Création, chargement, dimensions, faits, tests, questions métier |
| `tableau_de_bord/` | Rapport Power BI (5 pages), branché sur l'entrepôt |
| `presentation/` | Support de la soutenance |
| `docs/` | Réponses aux huit questions, choix techniques et captures |

## Dépendances

- Un projet Google Cloud avec BigQuery. Le bac à sable gratuit suffit.
- Cloud Shell, dans le navigateur : il contient déjà `bq` et `curl`.
- Power BI Desktop, sous Windows, à jour.

## Installation et exécution

Si votre projet Google Cloud ne s'appelle pas `entrepot-ventes`, changez ce nom dans `sql/02_chargement.sh` et dans les requêtes Power BI.

1. Dans Cloud Shell, importez les fichiers du dossier `sql/`.
2. Lancez `bash 02_chargement.sh`. Il crée les zones (`01_creation.sql`), télécharge les neuf fichiers et les charge ([capture](docs/captures/01_chargement_9_tables.png)).
3. Exécutez dans l'ordre, avec `bq query --use_legacy_sql=false < 03_dimensions.sql` par exemple, `03_dimensions.sql`, `04_faits.sql`, puis `05_tests_qualite.sql`. Les 12 tests doivent afficher OK ([capture](docs/captures/02_tests_qualite_bigquery.png)).
4. Ouvrez `tableau_de_bord/tableau_de_bord.pbip`, connectez votre compte Google, puis cliquez sur Actualiser.

Le script `06_questions_metier.sql` donne les mêmes réponses en SQL.

## Le tableau de bord

![Page Livraison et satisfaction](docs/captures/06_livraison_satisfaction.png)

Les autres pages sont dans `docs/captures/`.

## Quelques résultats

- Le chiffre d'affaires est de 13,5 millions de R$, pour 98 199 commandes.
- 6,8 % des commandes livrées arrivent en retard, et jusqu'à 19 % pour les achats de mars 2018.
- La note moyenne passe de 4,29 sur 5 à l'heure à 1,70 après plus de 7 jours de retard.
- 10 % des vendeurs font 67,5 % du chiffre d'affaires.

## Données

[Olist, Brazilian E-Commerce](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce), lues dans la [copie Hugging Face](https://huggingface.co/datasets/bulutttt/olist-raw-data) indiquée par l'énoncé. Le fond de carte vient de [Natural Earth](https://www.naturalearthdata.com/) (domaine public).

Le dépôt ne contient ni clé, ni mot de passe, ni fichier de données. Dans le bac à sable, les tables expirent au bout de 60 jours : il suffit de relancer les étapes 2 et 3.
