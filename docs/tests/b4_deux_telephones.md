# Test à deux téléphones — B4 en direct (chauffeur +1 → voyageur)

But : vérifier qu'un « +1 » du chauffeur apparaît sur la file B4 du voyageur
sans recharger l'écran, et mesurer le délai.

## Préparation

- Base distante à jour (toutes les migrations de `main` poussées), données de
  `supabase/seed.sql` en place.
- Réseau : les deux téléphones sur le **même Wi-Fi**, puis refaire la mesure
  en 4G sur l'iPhone.
- Lancer en **debug** pour avoir les journaux `[LL-RT]` :
  - Android (chauffeur1) : `flutter run -d <android> --dart-define-from-file=config/env.json`
  - iPhone (voyageur1) : `flutter run -d <iphone> --dart-define-from-file=config/env.json`
- Mettre l'heure des deux téléphones en automatique (le délai mesuré par le
  journal compare l'horloge du serveur à celle du téléphone).

## Étapes

| # | Android — chauffeur1@louage.test | iPhone — voyageur1@louage.test | Attendu |
|---|---|---|---|
| 1 | Se connecter, scanner `STATION-TUNIS-MONCEFBEY` (ou « Saisir le code »), choisir Sousse | | C3, puis C4 si aucun autre louage n'est devant |
| 2 | (si C3) faire partir/retirer le louage de tête avec agent1 | | C4 « en tête », 0/8 |
| 3 | | Se connecter. Accueil : DE = Station Moncef Bey, VERS = Sousse, « Voir les départs » | B3 : carte Sousse, 0/8, « En remplissage » |
| 4 | | Toucher la carte Sousse | B4 « Tunis → Sousse », 101 TU 1001, badge « En direct » |
| 5 | Appuyer **+1** une fois | Regarder les points | Un point se remplit, compteur 1/8, places libres 7, **sans rechargement ni scintillement** |
| 6 | Répéter +1 cinq fois, à ~5 s d'intervalle | Noter chaque délai (voir Mesure) | 6/8 |
| 7 | +1 jusqu'à 7/8 | | Pastille « Presque complet » ; B2 « Mes lignes » montre « 1 place restante » |
| 8 | +1 → 8/8 | | « Complet », bouton « Réserver une place · 12 DT » grisé avec l'explication |
| 9 | −1 | | 7/8, bouton réactivé |
| 10 | | Couper le Wi-Fi 40 s | Bandeau hors connexion ; badge « Mis à jour il y a … » après 30 s sans signal |
| 11 | +1 pendant la coupure | Rallumer le Wi-Fi | Le compteur rattrape la valeur dès la reconnexion (refetch), badge « En direct » |
| 12 | | Passer l'app en arabe (Profil → langue), revenir sur B4 | Titre « تونس ← سوسة », plaque et heures lisibles de gauche à droite, points remplis depuis la droite |

## Mesure du délai

Deux mesures, à noter pour chaque +1 de l'étape 6 :

1. **Journal (précis)** : dans la console `flutter run` de l'iPhone, chaque
   événement affiche
   `[LL-RT] passage <id> EN_REMPLISSAGE 3 places · commit → app 412 ms`
   = délai entre le commit en base et la réception sur le téléphone.
   L'affichage suit à la frame suivante (< 20 ms).
2. **Vidéo (de bout en bout)** : filmer les deux écrans côte à côte à 60 i/s
   (ou ralenti). Compter les images entre le doigt qui relâche +1 sur
   Android et le point qui se remplit sur l'iPhone. Délai = images ÷ 60.

Résultat à reporter : médiane et maximum sur 5 appuis, en Wi-Fi et en 4G.

| Réseau | Journal médiane / max | Vidéo médiane / max |
|---|---|---|
| Wi-Fi | | |
| 4G | | |

Cible : moins de 2 s de bout en bout (BNF-1).
