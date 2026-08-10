# Lystoria — Pack de ressources

Pack de ressources officiel de Lystoria pour Minecraft Java 26.2, format `88`.

Deux archives distinctes sont publiées, et elles n'ont pas le même rôle.

## Pack serveur — imposé

`lystoria-resourcepack-serveur.zip`

C'est celui que le serveur demande à la connexion, via `resource-pack` et `resource-pack-sha1`
dans `server.properties`. Il ne contient **que ce qui est nécessaire au bon fonctionnement du
jeu** :

- les traductions du Lys Noir en français, anglais et japonais ;
- la police `lothencia_lys_noir:arme_nommee`, qui affiche en runes les armes renommées ;
- les modèles et textures des objets du mod, dont le trusquin ancien et le métronome des
  Fondations.

**Il ne remplace aucune texture vanilla, et c'est délibéré.** Un pack serveur s'applique en
priorité maximale, au-dessus des packs personnels de chaque joueur. Y mettre des textures
reviendrait à écraser les choix visuels de tout le monde. Le validateur du dépôt de
développement refuse d'ailleurs qu'une texture vanilla entre dans ce pack.

Ses sources vivent dans [`pack/`](pack/).

## Matcha Flavoured 1.03 — optionnel

`lystoria-resourcepack-matcha-1.03.zip`

Distribution des assets de **Matcha Flavoured 1.03** par **Klei Wright**, sous licence
[CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/). Chacun l'installe s'il
le souhaite dans son dossier `resourcepacks/` et le place où il veut dans son empilement.

Seul l'arbre `assets/` est repris ; le `data/` de gameplay de Matcha est volontairement omis,
car les règles de jeu de Lystoria sont définies par son propre canon.

Les crédits amont sont embarqués dans `MATCHA-CREDITS.txt` de l'archive. Ni Klei Wright, ni
Ciren, ni aucune personne citée dans ces crédits n'approuve Lystoria ou cette adaptation.

Sa licence et ses métadonnées vivent dans [`matcha-pack/`](matcha-pack/). Les 2 688 assets
amont eux-mêmes ne sont pas versionnés ici : ils sont conservés intacts dans le dépôt de
développement et distribués uniquement dans l'archive publiée.

## Construction

`tools/build_resourcepack.ps1` produit les deux archives. Il attend l'arborescence du dépôt de
développement, où l'amont Matcha est conservé sous `lystoria-datapack/vendor/`.

Les archives sont **reproductibles** : horodatage ZIP fixe et ordre d'entrées stable, donc deux
exécutions successives donnent le même SHA. C'est indispensable, puisque `server.properties`
vérifie l'empreinte du fichier téléchargé.

> `resource-pack-sha1` attend un **SHA-1**, pas un SHA-256.

## Installation locale

Placer l'archive voulue dans `.minecraft/resourcepacks/`, puis l'activer dans
**Options → Packs de ressources**.
