# Guide d'utilisation d'iCONIQ

iCONIQ est une bibliothèque d'icônes personnelle pour le Mac, inspirée d'IconJar (sans lien avec ses auteurs). Ce guide décrit la version 1.1.9.

![La fenêtre d'iCONIQ avec des icônes de démonstration](img/biblio-fr.png)

## Installer

1. Téléchargez la [dernière version](https://github.com/starbudweiser/iCONIQ/releases/latest).
2. Décompressez-la et placez **iCONIQ.app** dans Applications.

Il faut macOS 14 Sonoma ou plus récent. L'interface suit la langue du Mac : français, anglais, espagnol ou italien (anglais sinon).

## Importer des icônes

Le bouton **Importer** propose trois choix. Vous pouvez aussi déposer des éléments sur la fenêtre.

| Choix | Ce qui se passe |
| --- | --- |
| Bibliothèque ou jar IconJar (⌘I) | Tout arrive dans un groupe iCONJAR, avec les étiquettes et les favoris. |
| Dossier d'icônes (⇧⌘I) | Chaque sous-dossier devient une collection. |
| Fichiers SVG, PNG, ICNS… | Ils vont dans la collection ouverte, sinon dans « Fichiers importés ». |

iCONIQ copie les fichiers dans sa bibliothèque et ne modifie pas l'original.

## Chercher et classer

- La barre latérale contient Toutes les icônes, Favoris, Utilisées récemment, MiCONE, vos groupes et collections, puis les portails.
- La recherche porte sur les noms et les étiquettes, sans tenir compte des accents.
- En bas de la fenêtre : fond des vignettes, tri (nom, date d'ajout, taille) et taille d'affichage.
- ⌘N crée une collection. Le bouton + à côté de Bibliothèque crée aussi des groupes et des séparateurs.
- Glissez groupes, collections et séparateurs pour les réorganiser.
- Glissez des icônes sur une collection pour les y déplacer, ou faites un clic droit puis « Déplacer vers ».

Pour sélectionner plusieurs icônes : ⌘-clic, ⇧-clic, un cadre tracé à la souris ou ⌘A. Échap désélectionne.

## Utiliser une icône

![Le panneau de détail](img/detail-fr.png)

- Double-clic ou ⌘C copie l'icône.
- Glissez-la vers le Finder ou une autre appli.
- Le panneau de détail (⌥⌘I) permet de la renommer, de l'étiqueter (étiquettes séparées par des virgules, puis Entrée), de la mettre en favori, de l'exporter en PNG (64 à 1024 px), de copier son code SVG ou de l'afficher dans le Finder.

## Supprimer

La suppression est définitive : le fichier quitte la bibliothèque d'iCONIQ. La touche Suppr demande confirmation. Le bouton corbeille, le menu contextuel et la suppression d'une collection ou d'un groupe agissent immédiatement, avec leurs fichiers.

## Portails

![Une page de démonstration ouverte dans un portail](img/portail-fr.png)

Sept sites sont proposés au départ (SVG Repo, Iconify, Lucide, Phosphor, Tabler Icons, Flaticon, Icons8). Le bouton + en ajoute un, avec une adresse de recherche facultative où `{q}` remplace le mot cherché. Un clic droit permet de le modifier ou de le supprimer.

- **Détecter** liste les icônes de la page. Cochez celles à garder, choisissez la collection, puis **Ajouter**.
- Le **viseur** active le mode capture : un clic sur une icône l'ajoute.
- Une image ou un ZIP téléchargé depuis le portail est importé directement.

Vérifiez la licence des icônes sur le site avant de les utiliser.

## Lien avec MiCONE

Chaque icône exportée par MiCONE arrive dans la collection « MiCONE », un point de chute avant classement. Une icône déplacée reste à sa place, et un nouvel export la met à jour en gardant ses favoris et ses étiquettes.

## Pilotage par IA

![Réglages, onglet Pilotage IA](img/ia-fr.png)

1. Réglages › Pilotage IA : cochez **Autoriser le pilotage par IA**.
2. Cliquez sur **Raccorder** à côté de votre IA (Claude Code, Claude Desktop, Cursor, Codex, Gemini CLI) ou copiez la commande, puis relancez l'IA.
3. Autorisez-la à son premier appel.

L'agent peut fabriquer l'icône d'une appli et celle de son dossier, la poser sur le dossier et ranger les deux dans la collection que vous confirmez. Vous pouvez définir les collections par défaut, des règles de rangement, la couleur des dossiers et la sauvegarde de l'icône remplacée. Les dossiers du système, Applications, les paquets d'appli et les racines de disque sont refusés.

Le serveur fonctionne quand iCONIQ est fermé. Il ne supprime aucune icône de la bibliothèque et n'envoie rien sur Internet ; votre IA suit ses propres règles de confidentialité.

## Mises à jour et dépannage

- Les mises à jour sont automatiques par défaut. Pour vérifier à la main : menu iCONIQ › Rechercher les mises à jour.
- Aperçus incorrects : Réglages › Général › Vider le cache des aperçus.
- Sauvegarde : copiez `~/Library/Application Support/iCONIQ/` avec iCONIQ fermé.
- Aucune icône détectée sur un portail : faites défiler la page et relancez, ou utilisez le mode capture.

## Aide et licence

Questions et bugs : [Issues GitHub](https://github.com/starbudweiser/iCONIQ/issues). Licence MIT, © 2026 Starbudweiser. Fourni en l'état, sans garantie. L'appli est gratuite ; vous pouvez [soutenir le projet](https://github.com/sponsors/starbudweiser).
