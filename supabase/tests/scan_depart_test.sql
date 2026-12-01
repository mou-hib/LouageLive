-- =====================================================================
-- Tests : scan des réservations (C5) et départ (C6) — migration scan_depart
-- Lancer : supabase test db
-- Tout s'exécute dans une transaction annulée à la fin.
-- Les appels RPC et les SELECT se font en rôle `authenticated` avec
-- request.jwt.claims (auth.uid()), comme depuis l'app.
-- =====================================================================
begin;
create extension if not exists pgtap with schema extensions;
select plan(42);

-- ---------------------------------------------------------------------
-- Données (superuser)
-- ---------------------------------------------------------------------
-- ligne L1 (12 DT) : P1 louage chauffeur1, tête, capacité 3
-- ligne L2 (20 DT) : P2 louage chauffeur2, tête, capacité 8
-- voyageur1 Mouhib Mejri, voyageur2 Amira Ben Salah, voyageur3 sans nom
insert into public.stations (id, nom, ville, code_qr) values
  ('eeeeeeee-0000-0000-0000-000000000001', 'Station test', 'Tunis', 'TEST-STATION');
insert into public.lignes (id, station_id, ville_arrivee, tarif) values
  ('ffffffff-0000-0000-0000-000000000001', 'eeeeeeee-0000-0000-0000-000000000001', 'TestSousse', 12),
  ('ffffffff-0000-0000-0000-000000000002', 'eeeeeeee-0000-0000-0000-000000000001', 'TestSfax',   20);

insert into auth.users (id, email, raw_app_meta_data, raw_user_meta_data) values
  ('aaaaaaaa-0000-0000-0000-000000000001', 'voyageur1@test.local', '{}', '{}'),
  ('aaaaaaaa-0000-0000-0000-000000000002', 'voyageur2@test.local', '{}', '{}'),
  ('aaaaaaaa-0000-0000-0000-000000000003', 'voyageur3@test.local', '{}', '{}'),
  ('cccccccc-0000-0000-0000-000000000001', 'chauffeur1@test.local', '{"role":"chauffeur"}', '{}'),
  ('cccccccc-0000-0000-0000-000000000002', 'chauffeur2@test.local', '{"role":"chauffeur"}', '{}');

update public.profils set prenom = 'Mouhib', nom = 'mejri'
where id = 'aaaaaaaa-0000-0000-0000-000000000001';
update public.profils set prenom = ' Amira ', nom = 'Ben Salah'
where id = 'aaaaaaaa-0000-0000-0000-000000000002';

insert into public.louages (id, immatriculation, capacite, chauffeur_id) values
  ('bbbbbbbb-0000-0000-0000-000000000001', 'T 001', 3, 'cccccccc-0000-0000-0000-000000000001'),
  ('bbbbbbbb-0000-0000-0000-000000000002', 'T 002', 8, 'cccccccc-0000-0000-0000-000000000002');

insert into public.passages (id, louage_id, ligne_id, etat, capacite, heure_entree, heure_debut_remplissage) values
  ('99999999-0000-0000-0000-000000000001', 'bbbbbbbb-0000-0000-0000-000000000001',
   'ffffffff-0000-0000-0000-000000000001', 'EN_REMPLISSAGE', 3, now() - interval '10 min', now()),
  ('99999999-0000-0000-0000-000000000002', 'bbbbbbbb-0000-0000-0000-000000000002',
   'ffffffff-0000-0000-0000-000000000002', 'EN_REMPLISSAGE', 8, now() - interval '10 min', now());

-- ---------------------------------------------------------------------
-- Structure
-- ---------------------------------------------------------------------
select has_function('public', 'scanner_reservation', array['text'], 'scanner_reservation(text) exists');
select is((select pg_get_function_result('public.scanner_reservation(text)'::regprocedure)),
  'jsonb', 'scanner_reservation returns jsonb');
select ok(not has_function_privilege('anon', 'public.scanner_reservation(text)', 'execute'),
  'scanner_reservation: not executable by anon');
select ok(has_function_privilege('authenticated', 'public.scanner_reservation(text)', 'execute'),
  'scanner_reservation: executable by authenticated');
select ok((select prosecdef and proconfig @> array['search_path=""']
           from pg_proc where oid = 'public.scanner_reservation(text)'::regprocedure),
  'scanner_reservation: SECURITY DEFINER + search_path');
select has_function('public', 'reservations_du_passage', array['uuid'], 'reservations_du_passage(uuid) exists');
select ok(not has_function_privilege('anon', 'public.reservations_du_passage(uuid)', 'execute'),
  'reservations_du_passage: not executable by anon');
select ok(has_function_privilege('authenticated', 'public.reservations_du_passage(uuid)', 'execute'),
  'reservations_du_passage: executable by authenticated');
select ok((select prosecdef and proconfig @> array['search_path=""']
           from pg_proc where oid = 'public.reservations_du_passage(uuid)'::regprocedure),
  'reservations_du_passage: SECURITY DEFINER + search_path');

-- Toutes les étapes suivantes en rôle authenticated
set local role authenticated;

-- voyageur1 + voyageur2 réservent P1 (2/3), voyageur3 réserve P2
set local request.jwt.claims to '{"sub":"aaaaaaaa-0000-0000-0000-000000000001","role":"authenticated"}';
select lives_ok($$select public.reserver_place('99999999-0000-0000-0000-000000000001')$$, 'voyageur1 books P1');
set local request.jwt.claims to '{"sub":"aaaaaaaa-0000-0000-0000-000000000002","role":"authenticated"}';
select lives_ok($$select public.reserver_place('99999999-0000-0000-0000-000000000001')$$, 'voyageur2 books P1');
set local request.jwt.claims to '{"sub":"aaaaaaaa-0000-0000-0000-000000000003","role":"authenticated"}';
select lives_ok($$select public.reserver_place('99999999-0000-0000-0000-000000000002')$$, 'voyageur3 books P2');

-- =====================================================================
-- reservations_du_passage : qui peut lire, ce qui est renvoyé
-- =====================================================================
select throws_ok($$select * from public.reservations_du_passage('99999999-0000-0000-0000-000000000001')$$,
  'P0001', 'ACCES_REFUSE', 'voyageur → ACCES_REFUSE');
set local request.jwt.claims to '{"sub":"cccccccc-0000-0000-0000-000000000002","role":"authenticated"}';
select throws_ok($$select * from public.reservations_du_passage('99999999-0000-0000-0000-000000000001')$$,
  'P0001', 'ACCES_REFUSE', 'another chauffeur''s passage → ACCES_REFUSE');

set local request.jwt.claims to '{"sub":"cccccccc-0000-0000-0000-000000000001","role":"authenticated"}';
select is((select count(*) from public.profils where id = 'aaaaaaaa-0000-0000-0000-000000000001'),
  0::bigint, 'RLS: chauffeur cannot SELECT a voyageur profile (hence the RPC)');
select is((select count(*) from public.reservations_du_passage('99999999-0000-0000-0000-000000000001')),
  2::bigint, 'chauffeur1 sees the 2 reservations of P1');
select is((select voyageur_prenom || ' ' || voyageur_initiale
           from public.reservations_du_passage('99999999-0000-0000-0000-000000000001')
           where id = (select id from public.reservations
                       where voyageur_id = 'aaaaaaaa-0000-0000-0000-000000000001')),
  'Mouhib M', 'first name + upper-cased initial only');

-- =====================================================================
-- scanner_reservation : erreurs
-- =====================================================================
-- codes relevés en superuser : un chauffeur ne voit pas (RLS) les
-- réservations d'un autre louage, comme un ticket montré au mauvais chauffeur
reset role;
create temporary table codes on commit drop as
  select voyageur_id, code_qr from public.reservations;
grant select on codes to authenticated;
set local role authenticated;

select throws_ok($$select public.scanner_reservation('pas-un-code')$$,
  'P0001', 'QR_RESERVATION_INVALIDE', 'unknown code → QR_RESERVATION_INVALIDE');
select is((select count(*) from public.reservations
           where passage_id = '99999999-0000-0000-0000-000000000002'),
  0::bigint, 'RLS: chauffeur1 cannot SELECT another louage''s reservations');
select throws_ok($$select public.scanner_reservation(
                   (select code_qr from codes
                    where voyageur_id = 'aaaaaaaa-0000-0000-0000-000000000003'))$$,
  'P0001', 'RESERVATION_AUTRE_LOUAGE', 'reservation of another louage → RESERVATION_AUTRE_LOUAGE');

set local request.jwt.claims to '{"sub":"aaaaaaaa-0000-0000-0000-000000000001","role":"authenticated"}';
select throws_ok($$select public.scanner_reservation(
                   (select code_qr from public.reservations
                    where voyageur_id = 'aaaaaaaa-0000-0000-0000-000000000001'))$$,
  'P0001', 'RESERVATION_AUTRE_LOUAGE', 'a voyageur cannot scan (even their own code)');

-- =====================================================================
-- scanner_reservation : succès (code avec espaces autour)
-- =====================================================================
set local request.jwt.claims to '{"sub":"cccccccc-0000-0000-0000-000000000001","role":"authenticated"}';
create temporary table scan_ok on commit drop as
  select public.scanner_reservation(
           '  ' || (select code_qr from public.reservations
                    where voyageur_id = 'aaaaaaaa-0000-0000-0000-000000000001') || E'\n') as j;
select is((select j ->> 'etat' from scan_ok), 'CONFIRMEE', 'scan: reservation CONFIRMEE');
select is((select j ->> 'voyageur_prenom' from scan_ok), 'Mouhib', 'scan: first name');
select is((select j ->> 'voyageur_initiale' from scan_ok), 'M', 'scan: initial of the last name');
select is((select (j ->> 'places')::int from scan_ok), 1, 'scan: 1 seat');
select is((select (j ->> 'tarif')::numeric from scan_ok), 12::numeric, 'scan: line fare');
select is((select (j ->> 'places_occupees')::int || '/' || (j ->> 'capacite') from scan_ok),
  '2/3', 'scan: louage still 2/3 (the seat was already counted)');
select is((select places_occupees from public.passages where id = '99999999-0000-0000-0000-000000000001'),
  2::smallint, 'plain SELECT: places_occupees unchanged');
select is((select etat::text from public.reservations
           where voyageur_id = 'aaaaaaaa-0000-0000-0000-000000000001'),
  'CONFIRMEE', 'plain SELECT: chauffeur sees the reservation CONFIRMEE');
select throws_ok($$select public.scanner_reservation(
                   (select code_qr from public.reservations
                    where voyageur_id = 'aaaaaaaa-0000-0000-0000-000000000001'))$$,
  'P0001', 'RESERVATION_DEJA_SCANNEE', 'second scan → RESERVATION_DEJA_SCANNEE');

-- =====================================================================
-- Expirée (pas encore passée par pg_cron) et annulée
-- =====================================================================
reset role;
update public.reservations
set date_creation = now() - interval '30 min', date_expiration = now() - interval '1 min'
where voyageur_id = 'aaaaaaaa-0000-0000-0000-000000000002';
set local role authenticated;

select is((select etat::text || ' ' || voyageur_prenom
           from public.reservations_du_passage('99999999-0000-0000-0000-000000000001')
           limit 1),
  'EN_ATTENTE Amira', 'pending first, first name trimmed');
select throws_ok($$select public.scanner_reservation(
                   (select code_qr from public.reservations
                    where voyageur_id = 'aaaaaaaa-0000-0000-0000-000000000002'))$$,
  'P0001', 'RESERVATION_EXPIREE', 'past expiry, still EN_ATTENTE → RESERVATION_EXPIREE');

set local request.jwt.claims to '{"sub":"aaaaaaaa-0000-0000-0000-000000000003","role":"authenticated"}';
select lives_ok($$select public.annuler_reservation(
                   (select id from public.reservations
                    where voyageur_id = 'aaaaaaaa-0000-0000-0000-000000000003'))$$,
  'voyageur3 cancels');
set local request.jwt.claims to '{"sub":"cccccccc-0000-0000-0000-000000000002","role":"authenticated"}';
select throws_ok($$select public.scanner_reservation(
                   (select code_qr from public.reservations
                    where passage_id = '99999999-0000-0000-0000-000000000002'))$$,
  'P0001', 'RESERVATION_ANNULEE', 'cancelled → RESERVATION_ANNULEE');
select is((select voyageur_prenom from public.reservations_du_passage('99999999-0000-0000-0000-000000000002')),
  null, 'no active reservation left on P2');

-- =====================================================================
-- C6 : départ bloqué puis confirmé ; C7 lit ses départs (SELECT simples)
-- =====================================================================
set local request.jwt.claims to '{"sub":"cccccccc-0000-0000-0000-000000000001","role":"authenticated"}';
select is((public.modifier_places('99999999-0000-0000-0000-000000000001', 1)).etat::text,
  'COMPLET', 'P1 is COMPLET (3/3)');
select throws_ok($$select public.confirmer_depart('99999999-0000-0000-0000-000000000001')$$,
  'P0001', 'RESERVATION_EN_ATTENTE', 'expired-but-not-swept reservation still blocks departure');

reset role;
select public.expirer_reservations();       -- ce que fait pg_cron chaque minute
set local role authenticated;
select is((select etat::text || ' ' || places_occupees from public.passages
           where id = '99999999-0000-0000-0000-000000000001'),
  'EN_REMPLISSAGE 2', 'expiry frees the seat: back to filling (C4), 2/3');

select lives_ok($$select public.modifier_places('99999999-0000-0000-0000-000000000001', 1)$$,
  'one more walk-in passenger → 3/3');
select is((public.confirmer_depart('99999999-0000-0000-0000-000000000001')).etat::text,
  'PARTI', 'full, nothing pending → PARTI');

-- C7 « Mes départs » : la requête de l'app, en SELECT simple
select is((select count(*)::int || ' ' || sum(p.places_occupees)::int || ' ' || sum(p.places_occupees * l.tarif)::int
           from public.passages p
           join public.louages lo on lo.id = p.louage_id
           join public.lignes l on l.id = p.ligne_id
           where lo.chauffeur_id = 'cccccccc-0000-0000-0000-000000000001'
             and p.etat = 'PARTI'
             and p.heure_depart >= date_trunc('day', now())),
  '1 3 36', 'C7: today 1 departure, 3 passengers, 36 DT');
select is((select count(*) from public.reservations
           where passage_id = '99999999-0000-0000-0000-000000000001' and etat = 'CONFIRMEE'),
  1::bigint, 'C7: 1 scanned reservation visible to the chauffeur');

select * from finish();
rollback;
