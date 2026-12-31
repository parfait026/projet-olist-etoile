# Choix techniques

**Pourquoi une étoile ?** Une question se résout avec une table de faits et une ou deux dimensions, au lieu de croiser neuf fichiers.

**Pourquoi l'article comme granularité ?** C'est le détail le plus fin d'Olist. Une commande peut contenir plusieurs produits et plusieurs vendeurs : à la granularité de la commande, on ne pourrait plus analyser les vendeurs.

**Pourquoi le retard et la note sont-ils dans `dim_commande` ?** Ils valent pour toute la commande. Répétés sur chaque article, ils compteraient plusieurs fois. Les mesures ramènent d'abord à une ligne par commande.

**Qui est un client ?** `customer_unique_id`. Dans Olist, `customer_id` change à chaque commande. Si une personne a plusieurs adresses, on garde la dernière.

**Qu'est-ce qu'un retard ?** Une livraison un jour postérieur au jour promis. Olist note la date promise à minuit : en comparant les heures, une commande livrée le jour promis serait comptée en retard à tort.

**Plusieurs avis pour une commande ?** On garde le dernier.

**Quelles commandes sont absentes des faits ?** Les 775 commandes sans aucun article, presque toutes annulées ou indisponibles. Elles restent dans `dim_commande`.

**À quoi sert le fichier de géolocalisation ?** À placer clients et vendeurs, puis à calculer la distance entre eux. Les points hors du Brésil sont écartés. La distance manque pour 552 articles, faute de code postal connu.

**Pourquoi `CREATE TABLE AS SELECT` et pas `INSERT` ?** Le bac à sable gratuit de BigQuery refuse `INSERT`. Cette instruction crée et remplit la table en une fois.

**Pourquoi des clés `NOT ENFORCED` ?** BigQuery ne contrôle pas les clés. Elles documentent le modèle ; le contrôle réel est fait par les tests 5, 6 et 7.

**Pourquoi pas de partition par date ?** Dans le bac à sable, une partition expire 60 jours après sa date. Nos données datent de 2016 à 2018 : elles disparaîtraient. On utilise `CLUSTER BY`.
