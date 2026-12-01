# Test sur téléphones — scan (C5), complet (C6), départ, mes départs (C7)

Comptes : chauffeur1 (Android, louage 101 TU 1001), voyageur1 (iPhone),
voyageur2 (2e téléphone ou émulateur, étapes 14 à 20), agent1 (navigateur,
SQL Editor, étape 21).

## Préparation

- Base distante à jour avec **toutes** les migrations de la branche, y
  compris `20261201090000_scan_depart.sql` (vérifier dans Supabase ›
  Database › Migrations).
- `parametres.duree_expiration_reservation_min` = 20.
- Lancer les deux apps en debug :
  `flutter run -d <device> --dart-define-from-file=config/env.json`
- chauffeur1 : scanner `STATION-TUNIS-MONCEFBEY`, ligne Sousse, jusqu'à
  être **en tête** (C4). Mettre les places à **5/8** avec +1.
- Écran du chauffeur à luminosité normale (le QR du voyageur passe au
  maximum tout seul sur B6).

## 1. Réserver puis scanner (C4 → C5)

| # | Téléphone | Action | Attendu |
|---|---|---|---|
| 1 | iPhone | B4 Sousse → Réserver → Confirmer | B6 s'ouvre avec le QR ; Android passe à **6/8**, ligne « 1 réservation à scanner · expire à HH:MM » |
| 2 | Android | « Scanner une réservation » | C5 plein écran : caméra, cadre blanc, consigne « Placez le QR du ticket du voyageur dans le cadre. », croix, lampe |
| 3 | Android | Viser le QR de l'iPhone | **Vibration** ; feuille du bas : puce verte « Réservation validée », Voyageur **Mouhib M.**, Places **1**, À encaisser **12 DT**, « La place était déjà comptée : le louage reste à 6/8. » |
| 4 | iPhone | Regarder | Bandeau vert « Réservation confirmée par le chauffeur… », puis B7 « Confirmée » |
| 5 | Android | « Retour au louage » | C4 à **6/8**, plus de ligne « réservation à scanner » |

## 2. Erreurs du scan (on reste sur la caméra)

| # | Action | Attendu |
|---|---|---|
| 6 | Android : rescanner le même QR (iPhone → onglet Réservations → ticket) | Bandeau rouge « Cette réservation a déjà été scannée. », la caméra reste ouverte ; viser encore le même QR ne renvoie rien pendant 3 s |
| 7 | Viser le QR **de la station** (affiche STATION-TUNIS-MONCEFBEY) | « Ce QR code n'est pas un ticket Louage Live. » |
| 8 | chauffeur2 en tête de Sfax ; voyageur2 réserve Sfax ; chauffeur1 scanne ce ticket | « Cette réservation est pour un autre louage. » (et la réservation reste en attente chez chauffeur2) |
| 9 | Réservation annulée par le voyageur (B6 → Annuler), puis scan du QR encore affiché ailleurs (capture d'écran) | « Le voyageur a annulé cette réservation. » |
| 10 | Une réservation expirée (voir étape 18), capture de son QR | « Cette réservation a expiré : elle n'est plus valable. » |
| 11 | Toucher « Fermer » du bandeau, puis la croix | Retour à C4 |

## 3. Complet, prêt à partir (C6 a)

| # | Action | Attendu |
|---|---|---|
| 12 | Android : +1 jusqu'à **8/8** | C6 : 8 gros points **rouges**, « 8/8 » énorme (88 px), puce « Complet » ; Réservations scannées **1/1** ; Passagers **8 · 96 DT** ; « Après votre départ, le louage suivant passe automatiquement en tête. » ; bouton noir « Confirmer le départ » |
| 13 | « Confirmer le départ » | Feuille « Confirmer le départ ? » : « 101 TU 1001 quitte la file Tunis → Sousse avec 8 passagers… » ; « Annuler » ne fait rien |

(Ne pas confirmer tout de suite : faire la partie 4 d'abord, ou recommencer
un passage pour la partie 5.)

## 4. Complet mais bloqué (C6 b)

| # | Action | Attendu |
|---|---|---|
| 14 | Android : −1 → 7/8. voyageur2 réserve Sousse | Android revient à **8/8** (la réservation compte) |
| 15 | Regarder Android | C6 **bloqué** : bandeau compact 8/8 + « Complet », alerte orange « 1 réservation pas encore scannée » / « Amira B. · expire à HH:MM (dans 19 min) », info « L'agent de station peut autoriser le départ. La réservation sera alors annulée. », bouton noir « Scanner une réservation », « Confirmer le départ » **grisé** |
| 16 | Attendre 1 min | « dans 18 min » (le décompte avance seul) |
| 17 | Android : « Scanner une réservation » → QR de voyageur2 → « Retour au louage » | C6 repasse **tout seul** à l'état prêt : Réservations scannées **2/2**, bouton noir actif |

Variante expiration (au lieu de 17) :
`update public.parametres set duree_expiration_reservation_min = 1;`
avant l'étape 14.

| # | Action | Attendu |
|---|---|---|
| 18 | Ne pas scanner, attendre ~1–2 min (pg_cron chaque minute) | La réservation expire, sa place est libérée : Android passe de C6 bloqué à **C4 7/8** (pas à C6 prêt : le louage n'est plus complet). voyageur2 voit B8 « Réservation expirée » |

Remettre : `update public.parametres set duree_expiration_reservation_min = 20;`

Course (optionnel) : C6 prêt affiché, voyageur2 réserve **pendant** que la
feuille « Confirmer le départ ? » est ouverte (avec un louage à 7/8 + +1
juste avant) → toucher Confirmer → la feuille se ferme, C6 passe en bloqué
avec le prénom de voyageur2.

## 5. Départ (PARTI → Bon voyage → C1)

| # | Action | Attendu |
|---|---|---|
| 19 | C6 prêt → « Confirmer le départ » → Confirmer | Écran « Bon voyage ! », « Tunis → Sousse · 8 passagers », « Le louage suivant passe en tête de la file. » |
| 20 | Attendre ~6 s (ou « Retour à l'accueil ») | C1 « Arrivé à la station ? ». Le louage suivant (chauffeur2 s'il était en file) passe en C4 et sonne |

Départ par l'agent (R5) : C6 bloqué, puis dans le SQL Editor en agent1 :

```sql
begin;
select set_config('request.jwt.claims',
  json_build_object('sub', (select id from auth.users where email = 'agent1@louage.test'),
                    'role', 'authenticated')::text, true);
set local role authenticated;
select public.autoriser_depart('<passage_id>');
commit;
```

| # | Action | Attendu |
|---|---|---|
| 21 | Lancer le SQL | Android affiche aussi « Bon voyage ! » puis C1 ; la réservation non scannée est annulée (B8 chez le voyageur) |

## 6. Mes départs (C7)

| # | Action | Attendu |
|---|---|---|
| 22 | C1 → « Mes départs » | Carte AUJOURD'HUI : « 2 départs », « 16 passagers » (selon les départs faits) ; une ligne par départ : heure, Tunis → Sousse, « 8/8 · 2 réservations », **96 DT** |
| 23 | Tirer vers le bas | Rafraîchit la liste |
| 24 | Compte sans départ aujourd'hui | « Aucun départ », « Aucun départ aujourd'hui… » |

## 7. Arabe (RTL) et hors connexion

| # | Action | Attendu |
|---|---|---|
| 25 | Langue → العربية, refaire 3, 12, 15, 19, 22 | Texte à droite, « 8/8 », « 12 د.ت »/DT, heures et plaques lisibles de gauche à droite, « خلال 18 دقيقة » |
| 26 | C6 prêt puis mode avion | Bandeau hors connexion, « Confirmer le départ » et « Scanner » grisés, chiffres conservés |
