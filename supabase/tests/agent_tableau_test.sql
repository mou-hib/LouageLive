-- =====================================================================
-- Tests : tableau de l'agent de station (D1, D2, D3, autoriser le départ)
-- Lancer : supabase test db
-- Pas de nouvelle RPC : ce fichier vérifie, en rôle `authenticated` avec
-- request.jwt.claims, les SELECT que l'app agent exécute (et ce que RLS
-- laisse voir), puis le scénario du téléphone : départ bloqué → agent
-- autorise → réservation annulée + voyageur notifié → le louage suivant
-- passe en tête. Tout s'exécute dans une transaction annulée à la fin.
-- =====================================================================
begin;
create extension if not exists pgtap with schema extensions;
select plan(30);

-- ---------------------------------------------------------------------
-- Données (superuser)
-- ---------------------------------------------------------------------
-- ligne L1 (Tunis → TestSousse) : agent1 ; P1 chauffeur1 tête COMPLET 8/8
--   (1 réservation EN_ATTENTE de voyageur1, 1 CONFIRMEE de voyageur2),
--   P2 chauffeur2 EN_ATTENTE, P3 louage sans chauffeur EN_ATTENTE,
--   P0 parti ce matin.
-- ligne L2 (Tunis → TestSfax) : agent2 ; P9 chauffeur3 tête 1/8
--   (1 réservation EN_ATTENTE de voyageur3).
insert into public.stations (id, nom, ville, code_qr) values
  ('eeeeeeee-0000-0000-0000-000000000001', 'Station test', 'Tunis', 'TEST-STATION');
insert into public.lignes (id, station_id, ville_arrivee, tarif) values
  ('ffffffff-0000-0000-0000-000000000001', 'eeeeeeee-0000-0000-0000-000000000001', 'TestSousse', 12),
  ('ffffffff-0000-0000-0000-000000000002', 'eeeeeeee-0000-0000-0000-000000000001', 'TestSfax',   20);

insert into auth.users (id, email, raw_app_meta_data, raw_user_meta_data) values
  ('aaaaaaaa-0000-0000-0000-000000000001', 'voyageur1@test.local', '{}', '{}'),
  ('aaaaaaaa-0000-0000-0000-000000000002', 'voyageur2@test.local', '{}', '{}'),
  ('aaaaaaaa-0000-0000-0000-000000000003', 'voyageur3@test.local', '{}', '{}'),
  ('cccccccc-0000-0000-0000-000000000001', 'chauffeur1@test.local', '{"role":"chauffeur"}', '{"prenom":"Karim","nom":"Saïdi"}'),
  ('cccccccc-0000-0000-0000-000000000002', 'chauffeur2@test.local', '{"role":"chauffeur"}', '{}'),
  ('cccccccc-0000-0000-0000-000000000003', 'chauffeur3@test.local', '{"role":"chauffeur"}', '{}'),
  ('dddddddd-0000-0000-0000-000000000001', 'agent1@test.local',
   '{"role":"agent","ligne_id":"ffffffff-0000-0000-0000-000000000001"}', '{"prenom":"Anis","nom":"Gharbi"}'),
  ('dddddddd-0000-0000-0000-000000000002', 'agent2@test.local',
   '{"role":"agent","ligne_id":"ffffffff-0000-0000-0000-000000000002"}', '{}');

update public.profils set prenom = 'Mouhib', nom = 'Mejri'
where id = 'aaaaaaaa-0000-0000-0000-000000000001';

insert into public.louages (id, immatriculation, capacite, chauffeur_id) values
  ('bbbbbbbb-0000-0000-0000-000000000001', 'T 001', 8, 'cccccccc-0000-0000-0000-000000000001'),
  ('bbbbbbbb-0000-0000-0000-000000000002', 'T 002', 8, 'cccccccc-0000-0000-0000-000000000002'),
  ('bbbbbbbb-0000-0000-0000-000000000003', 'T 003', 8, null),
  ('bbbbbbbb-0000-0000-0000-000000000009', 'T 009', 8, 'cccccccc-0000-0000-0000-000000000003'),
  ('bbbbbbbb-0000-0000-0000-000000000010', 'T 010', 8, null);

insert into public.passages
  (id, louage_id, ligne_id, etat, places_occupees, capacite, heure_entree, heure_debut_remplissage, heure_depart) values
  ('99999999-0000-0000-0000-000000000000', 'bbbbbbbb-0000-0000-0000-000000000010',
   'ffffffff-0000-0000-0000-000000000001', 'PARTI', 8, 8, now() - interval '3 h', now() - interval '3 h', now() - interval '5 min'),
  ('99999999-0000-0000-0000-000000000001', 'bbbbbbbb-0000-0000-0000-000000000001',
   'ffffffff-0000-0000-0000-000000000001', 'COMPLET', 8, 8, now() - interval '30 min', now() - interval '20 min', null),
  ('99999999-0000-0000-0000-000000000002', 'bbbbbbbb-0000-0000-0000-000000000002',
   'ffffffff-0000-0000-0000-000000000001', 'EN_ATTENTE', 0, 8, now() - interval '20 min', null, null),
  ('99999999-0000-0000-0000-000000000003', 'bbbbbbbb-0000-0000-0000-000000000003',
   'ffffffff-0000-0000-0000-000000000001', 'EN_ATTENTE', 0, 8, now() - interval '10 min', null, null),
  ('99999999-0000-0000-0000-000000000009', 'bbbbbbbb-0000-0000-0000-000000000009',
   'ffffffff-0000-0000-0000-000000000002', 'EN_REMPLISSAGE', 1, 8, now() - interval '30 min', now() - interval '20 min', null);

insert into public.reservations (id, passage_id, voyageur_id, etat, date_expiration) values
  ('77777777-0000-0000-0000-000000000001', '99999999-0000-0000-0000-000000000001',
   'aaaaaaaa-0000-0000-0000-000000000001', 'EN_ATTENTE', now() + interval '12 min'),
  ('77777777-0000-0000-0000-000000000002', '99999999-0000-0000-0000-000000000001',
   'aaaaaaaa-0000-0000-0000-000000000002', 'CONFIRMEE', now() + interval '5 min'),
  ('77777777-0000-0000-0000-000000000009', '99999999-0000-0000-0000-000000000009',
   'aaaaaaaa-0000-0000-0000-000000000003', 'EN_ATTENTE', now() + interval '12 min');

-- ---------------------------------------------------------------------
-- Structure utilisée par l'app
-- ---------------------------------------------------------------------
-- AgentRepository.fileDeLigne embarque profils!louages_chauffeur_id_fkey
select ok(exists (select 1 from pg_constraint
                  where conname = 'louages_chauffeur_id_fkey'
                    and conrelid = 'public.louages'::regclass),
  'FK louages_chauffeur_id_fkey exists (PostgREST embed hint of D1)');
select ok((select count(*) = 2 from pg_publication_tables
           where pubname = 'supabase_realtime' and schemaname = 'public'
             and tablename in ('passages', 'reservations')),
  'Realtime: passages and reservations are published');

set local role authenticated;

-- =====================================================================
-- agent1 : lectures du tableau (D1)
-- =====================================================================
set local request.jwt.claims to '{"sub":"dddddddd-0000-0000-0000-000000000001","role":"authenticated"}';

select is((select l.ville_arrivee
           from public.profils p join public.lignes l on l.id = p.ligne_id
           where p.id = auth.uid()),
  'TestSousse', 'agent1: reads their profile and their line');
select is((select count(*) from public.file_attente
           where ligne_id = 'ffffffff-0000-0000-0000-000000000001'),
  3::bigint, 'D1: 3 louages in the queue');
select is((select passage_id from public.file_attente
           where ligne_id = 'ffffffff-0000-0000-0000-000000000001' and rang = 1),
  '99999999-0000-0000-0000-000000000001'::uuid, 'D1: P1 is the head');
select is((select pr.prenom from public.louages lo
           join public.profils pr on pr.id = lo.chauffeur_id
           where lo.id = 'bbbbbbbb-0000-0000-0000-000000000001'),
  'Karim', 'D3: agent reads the chauffeur''s name');
select is((select count(*) from public.reservations r
           join public.passages p on p.id = r.passage_id
           where p.ligne_id = 'ffffffff-0000-0000-0000-000000000001'
             and p.etat in ('EN_ATTENTE', 'EN_REMPLISSAGE', 'COMPLET')
             and r.etat in ('EN_ATTENTE', 'CONFIRMEE')),
  2::bigint, 'D1: 2 active reservations on my line');
select is((select count(*) from public.reservations),
  2::bigint, 'RLS: agent1 sees no reservation of the other line');
select is((select count(*) from public.passages
           where ligne_id = 'ffffffff-0000-0000-0000-000000000001'
             and etat = 'PARTI'
             and heure_depart >= date_trunc('day', now())),
  1::bigint, 'D1: 1 departure today');
select is((select count(*) from public.reservations_du_passage('99999999-0000-0000-0000-000000000001')
           where etat = 'EN_ATTENTE'),
  1::bigint, 'D1: reservations_du_passage → 1 not scanned (Départ bloqué)');
select is((select voyageur_prenom || ' ' || voyageur_initiale
           from public.reservations_du_passage('99999999-0000-0000-0000-000000000001')
           where etat = 'EN_ATTENTE'),
  'Mouhib M', 'Autoriser sheet: voyageur first name + initial');
select throws_ok($$select * from public.reservations_du_passage('99999999-0000-0000-0000-000000000009')$$,
  'P0001', 'ACCES_REFUSE', 'reservations_du_passage of the other line → ACCES_REFUSE');

-- pas d'écriture directe
select throws_ok($$update public.passages set places_occupees = 7
                   where id = '99999999-0000-0000-0000-000000000001'$$,
  '42501', null, 'agent cannot UPDATE passages directly');
select throws_ok($$update public.reservations set etat = 'ANNULEE'
                   where id = '77777777-0000-0000-0000-000000000001'$$,
  '42501', null, 'agent cannot UPDATE reservations directly');

-- =====================================================================
-- Autres lignes : refus
-- =====================================================================
select throws_ok($$select public.autoriser_depart('99999999-0000-0000-0000-000000000009')$$,
  'P0001', 'ACCES_REFUSE', 'agent1: autoriser_depart on another line → ACCES_REFUSE');
select throws_ok($$select public.corriger_places('99999999-0000-0000-0000-000000000009', 2)$$,
  'P0001', 'ACCES_REFUSE', 'agent1: corriger_places on another line → ACCES_REFUSE');
select throws_ok($$select public.retirer_louage('99999999-0000-0000-0000-000000000009')$$,
  'P0001', 'ACCES_REFUSE', 'agent1: retirer_louage on another line → ACCES_REFUSE');

-- =====================================================================
-- D2 : corriger les places (min = réservations comptées)
-- =====================================================================
select throws_ok($$select public.corriger_places('99999999-0000-0000-0000-000000000001', 1)$$,
  'P0001', 'PLACES_SOUS_RESERVATIONS', 'D2: below the 2 counted reservations → PLACES_SOUS_RESERVATIONS');
select throws_ok($$select public.corriger_places('99999999-0000-0000-0000-000000000001', 9)$$,
  'P0001', 'LOUAGE_COMPLET', 'D2: above the capacity → LOUAGE_COMPLET');
select is((public.corriger_places('99999999-0000-0000-0000-000000000001', 7)).etat::text,
  'EN_REMPLISSAGE', 'D2: 8 → 7 puts the head back to EN_REMPLISSAGE');
select is((public.corriger_places('99999999-0000-0000-0000-000000000001', 8)).etat::text,
  'COMPLET', 'D2: 7 → 8 makes it COMPLET again');

-- =====================================================================
-- Scénario téléphone : agent1 autorise le départ bloqué de P1
-- =====================================================================
select is((public.autoriser_depart('99999999-0000-0000-0000-000000000001')).places_occupees,
  7::smallint, 'autoriser_depart: the louage leaves at 7/8');
select is((select etat::text from public.passages where id = '99999999-0000-0000-0000-000000000001'),
  'PARTI', 'autoriser_depart: P1 is PARTI');
select is((select passage_id from public.file_attente
           where ligne_id = 'ffffffff-0000-0000-0000-000000000001' and rang = 1),
  '99999999-0000-0000-0000-000000000002'::uuid, 'the next louage (P2) moves to the front');
select is((select etat::text from public.passages where id = '99999999-0000-0000-0000-000000000002'),
  'EN_REMPLISSAGE', 'P2 is now EN_REMPLISSAGE');

-- voyageur1 : sa réservation est annulée et il a une notification
set local request.jwt.claims to '{"sub":"aaaaaaaa-0000-0000-0000-000000000001","role":"authenticated"}';
select is((select etat::text from public.reservations where id = '77777777-0000-0000-0000-000000000001'),
  'ANNULEE', 'voyageur1 sees their reservation ANNULEE');
select is((select count(*) from public.notifications where type = 'RESERVATION_ANNULEE_AGENT'),
  1::bigint, 'voyageur1 received RESERVATION_ANNULEE_AGENT');

-- voyageur2 : sa réservation scannée reste confirmée
set local request.jwt.claims to '{"sub":"aaaaaaaa-0000-0000-0000-000000000002","role":"authenticated"}';
select is((select etat::text from public.reservations where id = '77777777-0000-0000-0000-000000000002'),
  'CONFIRMEE', 'voyageur2''s scanned reservation stays CONFIRMEE');

-- =====================================================================
-- D3 : agent1 retire la nouvelle tête P2 → P3 passe en tête
-- =====================================================================
set local request.jwt.claims to '{"sub":"dddddddd-0000-0000-0000-000000000001","role":"authenticated"}';
select is((public.retirer_louage('99999999-0000-0000-0000-000000000002')).etat::text,
  'RETIRE', 'D3: retirer_louage → RETIRE');
select is((select passage_id from public.file_attente
           where ligne_id = 'ffffffff-0000-0000-0000-000000000001' and rang = 1),
  '99999999-0000-0000-0000-000000000003'::uuid, 'D3: the louage behind (P3) moves to the front');

select * from finish();
rollback;
