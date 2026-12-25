"""iCONIQ, document « Présentation » (FR | EN)."""
from socle_pdf import *

d = Doc("presentation", ("Présentation", "Overview"), "cover-presentation.jpg")
d.cover(("Une bibliothèque d'icônes personnelle pour le Mac : importer, classer, retrouver et copier.",
         "A personal icon library for the Mac: import, sort, find and copy."))
d.toc()

d.opener("1", ("Pourquoi iCONIQ", "Why iCONIQ"),
         ("Des icônes téléchargées un peu partout finissent dans des dossiers qu'on ne retrouve plus. iCONIQ les range dans une seule bibliothèque, avec une recherche par nom et par étiquette.",
          "Icons downloaded here and there end up in folders nobody can find again. iCONIQ keeps them in one library that you search by name and tag."),
         "ch-library.jpg", ("Présentation", "Overview"))

d.add(title(("Présentation", "Overview"), ("Ce que fait iCONIQ", "What iCONIQ does")) +
      cards([("Importer", "Bibliothèques et jars IconJar, dossiers d'icônes, fichiers SVG, PNG, ICNS. Les fichiers sont copiés dans iCONIQ.",
              "Import", "IconJar libraries and jars, icon folders, SVG, PNG and ICNS files. iCONIQ keeps its own copy."),
             ("Classer", "Collections et groupes, séparateurs dans la barre latérale, étiquettes, favoris, liste des icônes utilisées récemment.",
              "Organize", "Collections and groups, separators in the sidebar, tags, favorites and a list of recently used icons."),
             ("Aller chercher", "Un navigateur intégré parcourt les sites d'icônes, détecte les icônes d'une page et les ajoute à la bibliothèque.",
              "Fetch", "A built-in browser visits icon sites, detects the icons on a page and adds them to the library."),
             ("Réutiliser", "Copie dans le presse-papiers, glisser vers une autre appli, export en PNG de 64 à 1024 px.",
              "Reuse", "Copy to the clipboard, drag into another app, export to PNG from 64 to 1024 px.")]),
      ("Présentation", "Overview"))

d.add(title(("La fenêtre", "The window"), ("Toute la bibliothèque sous les yeux", "The whole library at a glance")) +
      shot("biblio", ("La barre latérale à gauche, la grille au centre, la recherche et le bouton Importer en haut. Les icônes de la capture sont fictives.",
                      "Sidebar on the left, grid in the middle, search and Import button at the top. The icons shown are demo data.")),
      ("Présentation", "Overview"))

d.opener("2", ("Avec une IA", "With an AI"),
         ("Claude, Codex, Cursor ou Gemini CLI peuvent fabriquer l'icône d'une appli et la ranger pour vous.",
          "Claude, Codex, Cursor or Gemini CLI can make an app icon and file it for you."),
         "ch-ai.jpg", ("Pilotage IA", "AI control"), right=True)

d.add(title(("Pilotage IA", "AI control"), ("Désactivé tant que vous ne l'activez pas", "Off until you turn it on")) +
      shot("ia", ("Autorisation, clients, rangement par défaut, couleur de dossier et protection des dossiers.",
                  "Permission, clients, default filing, folder colour and folder protection."), width="84%") +
      note(("L'agent peut créer l'icône d'une appli et celle de son dossier, la poser sur le dossier et ranger les deux dans la collection que vous confirmez.",
            "The agent can make an app icon and its folder icon, set it on the folder and file both in the collection you confirm.")),
      ("Pilotage IA", "AI control"))

d.opener("3", ("En bref", "At a glance"),
         ("La fiche technique et les limites.", "Facts and limits."),
         "ch-import.jpg", ("En bref", "At a glance"))

d.add(title(("En bref", "At a glance"), ("Fiche technique", "Facts")) +
      table((["Sujet", "Détail"], ["Topic", "Detail"]),
            [(["Version", "1.1.9, licence MIT"], ["Version", "1.1.9, MIT license"]),
             (["Système", "macOS 14 Sonoma ou plus récent"], ["System", "macOS 14 Sonoma or later"]),
             (["Langues", "français, anglais, espagnol, italien"], ["Languages", "French, English, Spanish, Italian"]),
             (["Données", "~/Library/Application Support/iCONIQ/"], ["Data", "~/Library/Application Support/iCONIQ/"]),
             (["Mises à jour", "releases GitHub, signature Developer ID vérifiée"], ["Updates", "GitHub releases, Developer ID signature checked"])]) +
      h3(("À savoir", "Good to know")) +
      bullets([("La bibliothèque reste sur votre Mac. Les portails et la recherche de mises à jour utilisent Internet.", "The library stays on your Mac. Portals and the update check use the Internet."),
               ("Une suppression dans la bibliothèque est définitive.", "Deleting from the library is permanent."),
               ("Projet inspiré d'IconJar, sans lien avec ses auteurs.", "Inspired by IconJar, not affiliated with its authors.")]),
      ("En bref", "At a glance"))

d.chapter("4", ("Licence et soutien", "License and support"))
d.add(title(("Licence et soutien", "License and support"), ("Libre et gratuit", "Free and open source")) +
      identity("iCONIQ fait partie du DESKTOP MAC TOOLKIT.", "iCONIQ is part of the DESKTOP MAC TOOLKIT.") +
      text(["iCONIQ est publié sous <b>licence MIT</b>, en l'état et sans garantie. Le code source est sur <b>github.com/starbudweiser/iCONIQ</b>."],
           ["iCONIQ is released under the <b>MIT license</b>, as is and without warranty. The source code is at <b>github.com/starbudweiser/iCONIQ</b>."], tags=True) +
      note(("<b>♥ Soutenir le projet</b> : facultatif, aucune fonction n'est réservée. github.com/sponsors/starbudweiser",
            "<b>♥ Support the project</b>: optional, no feature is locked. github.com/sponsors/starbudweiser")) +
      stats([("4", ("langues", "languages")), ("11", ("outils pour les IA", "tools for AI agents")), ("1.1.9", ("version décrite ici", "version described here"))]),
      ("Licence", "License"))
