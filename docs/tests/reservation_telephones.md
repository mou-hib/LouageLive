# Test sur téléphones — réservation (B4 → B5 → B6 → B7 / B8)

Comptes : chauffeur1 (Android, louage 101 TU 1001), voyageur1 (iPhone),
voyageur2 (un 2e téléphone ou un émulateur, seulement pour l'étape 10).

## Préparation

- Base distante à jour avec les migrations de `main` (règles de l'étape 3a).
- Lancer les deux apps en debug :
  `flutter run -d <device> --dart-define-from-file=config/env.json`
  (iOS : le premier build installe le pod de `screen_brightness`).
- chauffeur1 : scanner `STATION-TUNIS-MONCEFBEY`, ligne Sousse, jusqu'à
  être **en tête** (C4), places à 5/8.
- Luminosité de l'iPhone réglée **basse** (pour voir le passage au maximum).

## 1. Réserver (B4 → B5 → B6)

| # | iPhone — voyageur1 | Attendu |
|---|---|---|
| 1 | Accueil → Voir les départs → Sousse (B4) | Bouton noir « Réserver une place · 12 DT » |
| 2 | Toucher le bouton | B5 : surtitre STATION MONCEF BEY, « Tunis → Sousse », filet rouge ; lignes Louage 101 TU 1001, places 5/8 (points), Départ estimé, Places réservées 1, À payer au chauffeur 12 DT ; encadré « Votre place est gardée 20 minutes… » (valeur de `parametres`) ; petit texte espèces / une réservation à la fois ; bouton noir et « Annuler » collés en bas |
| 3 | « Annuler » | Retour à B4, aucune réservation créée |
| 4 | Rouvrir B5, « Confirmer la réservation » | B6 s'ouvre ; **l'écran passe au maximum de luminosité** |
| 5 | Regarder Android | C4 passe à 6/8 tout seul (la place réservée est comptée) |
| 6 | Vérifier B6 | Fond gris, ticket : en-tête noir + filet rouge, QR noir sur blanc, puce orange « Expire dans 19:5x » qui décompte, « Montrez ce code au chauffeur », ligne pointillée, grille Louage / Départ estimé / Places 1 / À payer 12 DT |
| 7 | Revenir en arrière | La luminosité **revient** au réglage d'avant |
| 8 | B4 de nouveau | Le bouton est devenu « Afficher le ticket » et ouvre B6 (pas B5) |

## 2. Règles affichées (erreurs du backend)

| # | Action | Attendu |
|---|---|---|
| 9 | Avec la réservation en cours, ouvrir B5 d'une autre ligne (B3 → Sfax, si un louage s'y remplit) et confirmer | Bandeau rouge « Vous avez déjà une réservation en cours. » + « Afficher le ticket » |
| 10 | chauffeur1 monte à 8/8, voyageur2 ouvre B5 de Sousse | Bouton grisé « Ce louage est complet… ». (Si B5 était déjà ouvert avant le 8/8 et qu'on confirme : bandeau « Le louage est déjà complet. ») |

## 3. Hors connexion

| # | Action | Attendu |
|---|---|---|
| 11 | Ticket ouvert une fois, puis **mode avion**, tuer l'app, la relancer, onglet Réservations → Afficher le ticket | Le ticket s'ouvre depuis le téléphone (même QR), bandeau « Pas de connexion : ticket enregistré… » |
| 12 | Couper le mode avion | Le bandeau disparaît, les données se rafraîchissent |

## 4. Annuler (B6 → B8)

| # | Action | Attendu |
|---|---|---|
| 13 | B6 → « Annuler la réservation » (rouge) | Feuille : titre, explication, bouton rouge « Annuler la réservation », « Garder ma place » |
| 14 | « Garder ma place » | Rien ne change |
| 15 | Recommencer → bouton rouge | B8 : icône sur fond rouge pâle, « Réservation annulée », « … à HH:MM » ; C4 Android redescend d'une place ; carte en direct du même louage s'il reste des places |
| 16 | « Réserver à nouveau » | B5 du même louage |
| 17 | Onglet Réservations | Section PASSÉES : Tunis → Sousse, date · heure · 12 DT, puce « Annulée » |

## 5. Expiration (B8 expirée)

Attendre la fin du décompte (20 min), **ou** pour aller vite, dans
Supabase › SQL Editor (à remettre à 20 après) :
`update public.parametres set duree_expiration_reservation_min = 1;`

| # | Action | Attendu |
|---|---|---|
| 18 | Réserver, laisser B6 ouvert jusqu'à 00:00 | La puce reste à 00:00 jusqu'à **1 min** (tâche pg_cron chaque minute), puis B8 « Réservation expirée », « …pas été scannée avant HH:MM » ; C4 Android reperd la place |

Ne pas oublier : `update public.parametres set duree_expiration_reservation_min = 20;`

## 6. Scan par le chauffeur (CONFIRMEE → bannière → B7)

Depuis l'étape 3e, scanner avec le bouton « Scanner une réservation » du
chauffeur (voir `scan_depart_telephones.md`). Sans 2e téléphone, simuler le
scan **en tant que chauffeur1** dans le SQL Editor (remplacer le code par
celui de la réservation, visible dans la table `reservations`) :

```sql
begin;
select set_config('request.jwt.claims',
  json_build_object('sub', (select id from auth.users where email = 'chauffeur1@louage.test'),
                    'role', 'authenticated')::text, true);
set local role authenticated;
select public.scanner_reservation('<code_qr>');
commit;
```

| # | Action | Attendu |
|---|---|---|
| 19 | B6 ouvert, lancer le SQL | Bandeau vert « Réservation confirmée par le chauffeur. Bon voyage ! », le bouton d'annulation disparaît, puis ~2 s après : onglet Réservations (B7), puce « Confirmée » |

## 7. Arabe (RTL)

| # | Action | Attendu |
|---|---|---|
| 20 | Profil → العربية, rouvrir un ticket | Titre « تونس ← سوسة », texte aligné à droite, **QR identique (non inversé)** et toujours scannable, plaque, heure, « 12 د.ت » et le décompte lisibles de gauche à droite |
| 21 | B5 et B7 en arabe | Pas de texte coupé, grille et lignes en miroir |
