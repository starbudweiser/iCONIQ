"""iCONIQ, document « Guide d'utilisation » (FR | EN)."""
from socle_pdf import *

d = Doc("guide", ("Guide d'utilisation", "User Guide"), "cover-guide.jpg")
d.cover(("Installer, importer, classer, aller chercher des icônes en ligne et les confier à une IA.",
         "Install, import, organize, fetch icons online and hand the work to an AI."))
d.toc()

# 1
d.opener("1", ("Installer et importer", "Install and import"),
         ("La première ouverture et les trois façons d'ajouter des icônes.", "First launch and the three ways to add icons."),
         "ch-import.jpg", ("Import", "Import"))

d.add(title(("Démarrer", "Getting started"), ("Installation et import", "Install and import")) +
      steps([("<b>Installer.</b> Téléchargez la dernière version sur github.com/starbudweiser/iCONIQ/releases, décompressez-la et placez iCONIQ.app dans Applications.",
              "<b>Install.</b> Download the latest release from github.com/starbudweiser/iCONIQ/releases, unzip it and move iCONIQ.app to Applications."),
             ("<b>IconJar.</b> Importer, puis « Bibliothèque ou jar IconJar » (⌘I). Le tout arrive dans un groupe iCONJAR, avec les étiquettes et les favoris.",
              "<b>IconJar.</b> Import, then “IconJar library or jar” (⌘I). Everything lands in an iCONJAR group, with tags and favorites."),
             ("<b>Dossier.</b> « Dossier d'icônes » (⇧⌘I) : chaque sous-dossier devient une collection.",
              "<b>Folder.</b> “Icon folder” (⇧⌘I): each subfolder becomes a collection."),
             ("<b>Fichiers.</b> Choisissez des fichiers ou déposez-les sur la fenêtre. Ils vont dans la collection ouverte, sinon dans « Fichiers importés ».",
              "<b>Files.</b> Pick files or drop them on the window. They go to the open collection, otherwise to “Imported files”.")]) +
      note(("iCONIQ copie les fichiers dans sa bibliothèque. La bibliothèque IconJar d'origine n'est pas modifiée.",
            "iCONIQ copies the files into its own library. Your original IconJar library is left untouched.")),
      ("Import", "Import"))

# 2
d.opener("2", ("La bibliothèque", "The library"),
         ("Se repérer, chercher, classer et réutiliser une icône.", "Find your way around, search, sort and reuse an icon."),
         "ch-library.jpg", ("Bibliothèque", "Library"), right=True)

d.add(title(("Bibliothèque", "Library"), ("La fenêtre", "The window")) +
      shot_marked("biblio", [(15, 7.5), (15, 29), (15, 44), (64, 3), (99, 3), (77, 98)],
            [("Toutes les icônes, Favoris, Utilisées récemment et MiCONE.", "All icons, Favorites, Recently used and MiCONE."),
             ("Vos groupes, collections et séparateurs.", "Your groups, collections and separators."),
             ("Les portails, des sites d'icônes à parcourir.", "Portals: icon sites you can browse."),
             ("Recherche par nom ou étiquette, sans tenir compte des accents.", "Search by name or tag, accents ignored."),
             ("Le bouton Importer.", "The Import button."),
             ("Fond des vignettes, tri (nom, date d'ajout, taille) et taille d'affichage.", "Thumbnail background, sort order (name, date added, size) and zoom.")]),
      ("Bibliothèque", "Library"))

d.add(title(("Détail", "Details"), ("Nom, étiquettes, export", "Name, tags, export")) +
      shot("detail", ("Le panneau de détail (⌥⌘I) montre l'icône sélectionnée.", "The detail panel (⌥⌘I) shows the selected icon.")) +
      bullets([("Renommez l'icône ou écrivez ses étiquettes, séparées par des virgules, puis validez avec Entrée.", "Rename the icon or type its tags, separated by commas, then press Return."),
               ("Copier, favori, export PNG (64, 128, 256, 512 ou 1024 px), copie du code SVG, affichage dans le Finder.", "Copy, favorite, PNG export (64, 128, 256, 512 or 1024 px), copy SVG code, show in Finder.")]),
      ("Bibliothèque", "Library"))

d.add(title(("Gestes", "Gestures"), ("Sélectionner, déplacer, supprimer", "Select, move, delete")) +
      table((["Pour", "Faire"], ["To", "Do this"]),
            [(["Copier une icône", "double-clic, ou ⌘C"], ["Copy an icon", "double-click, or ⌘C"]),
             (["Sélectionner plusieurs icônes", "⌘-clic, ⇧-clic, cadre tracé à la souris, ⌘A"], ["Select several icons", "⌘-click, ⇧-click, drag a rectangle, ⌘A"]),
             (["Désélectionner", "Échap ou clic dans le vide"], ["Deselect", "Escape or click on empty space"]),
             (["Ranger", "glisser vers une collection de la barre latérale, ou clic droit, « Déplacer vers »"], ["File away", "drag onto a sidebar collection, or right-click, “Move to”"]),
             (["Utiliser ailleurs", "glisser l'icône vers le Finder ou une autre appli"], ["Use elsewhere", "drag the icon to Finder or another app"]),
             (["Créer une collection", "⌘N, ou + à côté de Bibliothèque (collection ou groupe)"], ["New collection", "⌘N, or + next to Library (collection or group)"]),
             (["Réorganiser", "glisser les groupes, collections et séparateurs"], ["Reorder", "drag groups, collections and separators"])]) +
      note(("<b>Suppression définitive.</b> La touche Suppr demande confirmation. La corbeille du panneau de détail, le menu contextuel et la suppression d'une collection ou d'un groupe agissent tout de suite, fichiers compris.",
            "<b>Deletion is permanent.</b> The Delete key asks for confirmation. The trash button, the context menu and deleting a collection or group act at once, files included."), dark=True),
      ("Bibliothèque", "Library"))

# 3
d.opener("3", ("Portails et MiCONE", "Portals and MiCONE"),
         ("Aller chercher des icônes en ligne, ou les recevoir de MiCONE.", "Fetch icons online, or receive them from MiCONE."),
         "ch-portals.jpg", ("Portails", "Portals"))

d.add(title(("Portails", "Portals"), ("Parcourir et ajouter", "Browse and add")) +
      shot("portail", ("Un portail de démonstration. Détecter affiche la liste des icônes à droite, comme sur la capture anglaise.",
                       "A demo portal. Detect lists the page's icons on the right.")) +
      bullets([("Sept sites sont proposés au départ. + en ajoute un ; clic droit pour le modifier ou le supprimer.", "Seven sites are preset. + adds one; right-click to edit or delete it."),
               ("Détecter liste les icônes, vous cochez celles à ajouter et choisissez la collection.", "Detect lists the icons; tick the ones you want and pick the collection."),
               ("Le viseur active le mode capture : un clic sur une icône l'ajoute.", "The crosshair turns on capture mode: one click on an icon adds it."),
               ("Une image ou un ZIP téléchargé ici est importé.", "An image or ZIP downloaded here is imported.")]) +
      note(("Vérifiez la licence des icônes sur le site avant de les utiliser.", "Check the icons' license on the site before using them.")),
      ("Portails", "Portals"))

d.add(title(("MiCONE", "MiCONE"), ("Les icônes arrivent seules", "Icons arrive on their own")) +
      text(["MiCONE est l'appli de fabrication d'icônes de la même collection. Chaque icône qu'elle exporte arrive dans la collection « MiCONE », point de chute avant classement.",
            "Une icône déplacée reste à sa nouvelle place. Si vous l'exportez de nouveau, elle est mise à jour sur place et garde ses favoris et ses étiquettes."],
           ["MiCONE is the icon maker from the same collection. Every icon it exports arrives in the “MiCONE” collection, a landing spot before filing.",
            "An icon you move stays where you put it. Export it again and it is updated in place, keeping its favorite mark and tags."], tags=True) +
      note(("Il n'y a rien à régler. Réglages › Général indique si MiCONE est installé et ouvre le dossier de dépôt.",
            "There is nothing to set up. Settings › General shows whether MiCONE is installed and opens the drop folder.")),
      ("MiCONE", "MiCONE"))

# 4
d.opener("4", ("Pilotage par IA", "AI control"),
         ("Laisser une IA fabriquer, poser et ranger des icônes.", "Let an AI make, apply and file icons."),
         "ch-ai.jpg", ("Pilotage IA", "AI control"), right=True)

d.add(title(("Pilotage IA", "AI control"), ("Raccorder votre IA", "Connect your AI")) +
      shot("ia", ("Réglages, onglet Pilotage IA.", "Settings, AI control tab."), width="72%") +
      steps([("Ouvrez Réglages › Pilotage IA et cochez « Autoriser le pilotage par IA ».", "Open Settings › AI control and tick “Allow AI control”."),
             ("Cliquez sur Raccorder à côté de votre IA (ou « Copier la commande »), puis relancez-la.", "Click Connect next to your AI (or “Copy the command”), then restart it."),
             ("À son premier appel, autorisez-la une fois.", "On its first call, allow it once.")]),
      ("Pilotage IA", "AI control"))

d.add(title(("Pilotage IA", "AI control"), ("Règles et protections", "Rules and safeguards")) +
      table((["Réglage", "Effet"], ["Setting", "Effect"]),
            [(["Rangement par défaut", "collection proposée pour les icônes d'appli et de dossier ; vous confirmez"], ["Default filing", "collection suggested for app and folder icons; you confirm"]),
             (["Règles", "si le chemin ou le nom contient un mot, proposer une autre collection"], ["Rules", "if the path or name contains a word, suggest another collection"]),
             (["Fabrication", "couleur de dossier, motif gravé, retrait du fond de l'image"], ["Making", "folder colour, engraved motif, image background removal"]),
             (["Sauvegarde", "l'ancienne icône d'un dossier est conservée"], ["Backup", "a folder's previous icon is kept"]),
             (["Refus", "dossiers du système, Applications, paquets d'appli, racines de disque"], ["Refused", "system folders, Applications, app bundles, disk roots"]),
             (["Journal", "les dernières commandes reçues"], ["Log", "the latest commands received"])]) +
      note(("Le serveur fonctionne même quand iCONIQ est fermé. Il ne supprime aucune icône de la bibliothèque et n'envoie rien sur Internet. Votre IA, elle, suit ses propres règles de confidentialité.",
            "The server works even when iCONIQ is closed. It deletes no icon from the library and sends nothing over the Internet. Your AI follows its own privacy rules.")),
      ("Pilotage IA", "AI control"))

# 5
d.chapter("5", ("Mises à jour et dépannage", "Updates and troubleshooting"))
d.add(title(("Entretien", "Upkeep"), ("Mises à jour et dépannage", "Updates and troubleshooting")) +
      table((["Situation", "Que faire"], ["Situation", "What to do"]),
            [(["Mettre à jour", "automatique par défaut ; menu iCONIQ › Rechercher les mises à jour, ou Réglages › Général"], ["Updating", "automatic by default; iCONIQ menu › Check for updates, or Settings › General"]),
             (["Aperçus incorrects", "Réglages › Général › Vider le cache des aperçus"], ["Wrong previews", "Settings › General › Clear the preview cache"]),
             (["Sauvegarder la bibliothèque", "copier le dossier ~/Library/Application Support/iCONIQ/ avec iCONIQ fermé"], ["Back up the library", "copy ~/Library/Application Support/iCONIQ/ while iCONIQ is closed"]),
             (["Aucune icône détectée", "faire défiler la page puis relancer, ou utiliser le mode capture"], ["No icon detected", "scroll the page and detect again, or use capture mode"]),
             (["Langue", "iCONIQ suit la langue du Mac (français, anglais, espagnol, italien ; anglais sinon)"], ["Language", "iCONIQ follows the Mac's language (French, English, Spanish, Italian; English otherwise)"])]) +
      identity("Questions et bugs : github.com/starbudweiser/iCONIQ/issues", "Questions and bugs: github.com/starbudweiser/iCONIQ/issues") +
      note(("Licence MIT, © 2026 Starbudweiser. Fourni en l'état, sans garantie.", "MIT License, © 2026 Starbudweiser. Provided as is, without warranty.")),
      ("Dépannage", "Troubleshooting"))
