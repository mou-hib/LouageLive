# Test sur téléphones — agent de station (D1, autoriser le départ, D2, D3)

Comptes : agent1 (ligne Tunis → Sousse, Anis Gharbi), chauffeur1 (Android,
101 TU 1001), chauffeur2 (2e Android ou émulateur, 102 TU 1002), voyageur1
(iPhone). Optionnel : chauffeur3 (103 TU 1003) pour la partie 4.

## Préparation

- Base distante à jour avec **toutes** les migrations de la branche (aucune
  nouvelle migration sur feature/agent). Vérifier dans Supabase › Database ›
  Migrations que `20261127180000_renommer_type_notification` et
  `20261201090000_scan_depart` sont là.
- `parametres.duree_expiration_reservation_min` = 20.
- Aucun louage dans la file Tunis → Sousse au départ (sinon le retirer en D3).
- Lancer les apps en debug :
  `flutter run -d <device> --dart-define-from-file=config/env.json`

## 1. Tableau de l'agent (D1)

| # | Téléphone | Action | Attendu |
|---|---|---|---|
| 1 | agent1 | Se connecter | D1 : barre « Tunis → Sousse », « Agent · Station Moncef Bey », bande rouge 6 px, « En direct » (point rouge), avatar **AG**. Pas de barre d'onglets en bas |
| 2 | agent1 | Regarder | Trois chiffres : **0** louage en file, **0** réservation active, départs aujourd'hui (selon la journée). « Aucun louage dans la file pour l'instant. », bouton noir « Ajouter un louage à la file », bouton texte « Nouveau chauffeur » |
| 3 | chauffeur1 | Scanner `STATION-TUNIS-MONCEFBEY`, ligne Sousse | agent1, **sans toucher** : une ligne apparaît, badge **1 rouge**, 101 TU 1001, « En remplissage · 0/8 » ; chiffre louages = 1 |
| 4 | chauffeur2 | Rejoindre la même ligne | agent1 : 2e ligne, badge 2 gris, 102 TU 1002, « En attente depuis HH:MM » |
| 5 | agent1 | « Ajouter un louage à la file », retour ; « Nouveau chauffeur », retour | Écran « Bientôt disponible » (D4 / D5 à venir) |
| 6 | agent1 | Toucher l'avatar | Feuille : Anis Gharbi, « Agent · Station Moncef Bey », Langue, « Se déconnecter » |

## 2. Départ bloqué → l'agent autorise (scénario principal)

| # | Téléphone | Action | Attendu |
|---|---|---|---|
| 7 | chauffeur1 | +1 jusqu'à **7/8** | agent1 : « En remplissage · 7/8 » |
| 8 | iPhone | B4 Sousse → Réserver → Confirmer | chauffeur1 : C6 **bloqué** (8/8, « 1 réservation pas encore scannée »). agent1 : ligne 1 « Complet · 8/8 » (rouge), chiffre réservations = **1** |
| 9 | agent1 | Regarder | Alerte orange **« Départ bloqué »**, 101 TU 1001, « 1 réservation n'est pas scannée. Elle expire à HH:MM. » (même heure que sur C6), bouton contour « Autoriser le départ » |
| 10 | agent1 | « Autoriser le départ » | Feuille « Autoriser le départ de 101 TU 1001 ? » : Réservation non scannée **Mouhib M. · 1 place**, Expire à **HH:MM**, Le louage part à **7/8**, phrase « La réservation est annulée… ne peut pas être annulée. », bouton rouge foncé « Annuler la réservation et autoriser », bouton texte « Attendre le voyageur » |
| 11 | agent1 | « Attendre le voyageur » | La feuille se ferme, rien ne change sur les 3 téléphones |
| 12 | agent1 | « Autoriser le départ » → « Annuler la réservation et autoriser » | agent1 : message « 101 TU 1001 est parti. Le louage suivant passe en tête. », l'alerte disparaît, **102 TU 1002 passe en 1re ligne avec le badge rouge**, « En remplissage · 0/8 » ; louages en file 1, réservations 0, départs +1 |
| 13 | chauffeur1 | Regarder | « Bon voyage ! », puis C1 |
| 14 | iPhone | Regarder | B8 **« Réservation annulée »** (le ticket n'est plus valable) |
| 15 | chauffeur2 | Regarder | Passe en C4 et sonne (« C'est votre tour ») |

Variante : à l'étape 10, chauffeur1 scanne le QR de l'iPhone pendant que la
feuille est ouverte → la feuille de l'agent **se ferme seule** et l'alerte
disparaît (le louage n'est plus bloqué).

## 3. Corriger les places (D2)

| # | Téléphone | Action | Attendu |
|---|---|---|---|
| 16 | chauffeur2 | +1 jusqu'à 5/8 ; iPhone réserve Sousse | agent1 : « En remplissage · 6/8 », réservations 1 |
| 17 | agent1 | ⋮ de la ligne 1 | Feuille 102 TU 1002 : « Corriger les places », « Retirer de la file » |
| 18 | agent1 | ⋮ de toute autre ligne (s'il y en a) | Seulement « Retirer de la file » |
| 19 | agent1 | « Corriger les places » | D2 : barre simple (sans bande rouge), titre 102 TU 1002 ; « DANS L'APP 6/8 » (gris) et « COMPTÉ SUR PLACE 6/8 » (bord noir) ; points + touches −1 / +1 ; aide « … Minimum 1 : une réservation est déjà comptée. » ; « Enregistrer 6/8 » **grisé** |
| 20 | agent1 | −1 ×5 | S'arrête à **1/8** (−1 grisé) ; « Enregistrer 1/8 » actif |
| 21 | agent1 | +1 jusqu'à 6/8 | « Enregistrer 6/8 » de nouveau grisé |
| 22 | agent1 | +1 → 7/8 → « Enregistrer 7/8 » | Retour à D1, message « Places corrigées : 7/8. », ligne « En remplissage · 7/8 » ; chauffeur2 voit **7/8** en direct |

## 4. Retirer de la file (D3)

| # | Téléphone | Action | Attendu |
|---|---|---|---|
| 23 | chauffeur3 | Rejoindre la ligne | agent1 : 2e ligne 103 TU 1003 |
| 24 | agent1 | ⋮ ligne 1 → « Retirer de la file » | Feuille « Retirer 102 TU 1002 de la file ? » : Position **1er**, Ensuite **103 TU 1003 passe en tête**, Chauffeur prévenu **Oui · Nabil H.**, phrase, bouton rouge foncé « Retirer de la file », « Garder dans la file » |
| 25 | agent1 | « Garder dans la file » | Rien ne change |
| 26 | agent1 | Rouvrir → « Retirer de la file » | « 102 TU 1002 a été retiré de la file. » ; 103 TU 1003 en tête ; chauffeur2 : C8 « retiré par l'agent » ; iPhone : sa réservation (étape 16) passe à « Annulée » |
| 27 | agent1 | ⋮ du dernier louage → Retirer | Ensuite « Aucun louage derrière » |

## 5. Arabe (RTL) et hors connexion

| # | Action | Attendu |
|---|---|---|
| 28 | Avatar → Langue → العربية, refaire 2, 9, 10, 19, 24 | Texte à droite ; « 8/8 », heures et plaques lisibles de gauche à droite ; badge de rang à droite, ⋮ à gauche ; −1 à droite, +1 à gauche |
| 29 | agent1 en mode avion | Bandeau hors connexion ; ⋮ et « Autoriser le départ » grisés ; « Mis à jour il y a X s » ; les chiffres restent |
| 30 | Réactiver le réseau | « En direct » revient, la file se met à jour toute seule |
