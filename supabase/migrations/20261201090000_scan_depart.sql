-- =====================================================================
-- Louage Live — scan des réservations (C5) et départ (C6)
-- =====================================================================
--  scanner_reservation : mêmes contrôles et mêmes codes d'erreur, mais
--    renvoie ce que C5 affiche. Le chauffeur ne peut pas lire le profil
--    d'un voyageur (RLS profils) : la fonction donne seulement le prénom
--    et l'initiale du nom, le tarif de la ligne et les places du louage.
--    Le code est nettoyé (espaces, retours à la ligne) avant la recherche.
--    Le type de retour change (reservations → jsonb) : drop + create.
--  reservations_du_passage : réservations actives (EN_ATTENTE puis
--    CONFIRMEE) d'un passage, avec prénom + initiale, pour C4 / C6.
--    Même règle d'accès que confirmer_depart (_peut_gerer).
--
-- Ordre des verrous inchangé : passage d'abord, puis sa réservation.
-- =====================================================================


-- ---------- C5 : scanner_reservation ----------
drop function public.scanner_reservation(text);

create function public.scanner_reservation(p_code_qr text)
returns jsonb
language plpgsql security definer set search_path = ''
as $$
declare
  v_code text := btrim(coalesce(p_code_qr, ''), E' \t\r\n');
  v_passage_id uuid;
  v public.passages;
  r public.reservations;
  v_tarif numeric;
  v_prenom text;
  v_nom text;
begin
  select passage_id into v_passage_id
  from public.reservations where code_qr = v_code;
  if not found then
    raise exception 'QR_RESERVATION_INVALIDE';
  end if;
  if not public._peut_gerer(v_passage_id) then
    raise exception 'RESERVATION_AUTRE_LOUAGE';
  end if;

  select * into v from public.passages where id = v_passage_id for update;
  select * into r from public.reservations where code_qr = v_code for update;

  if r.etat = 'CONFIRMEE' then raise exception 'RESERVATION_DEJA_SCANNEE'; end if;
  if r.etat = 'ANNULEE'   then raise exception 'RESERVATION_ANNULEE';      end if;
  -- expirée, même si pg_cron ne l'a pas encore passée en EXPIREE
  if r.etat = 'EXPIREE' or r.date_expiration < now() then
    raise exception 'RESERVATION_EXPIREE';
  end if;

  update public.reservations
  set etat = 'CONFIRMEE', date_confirmation = now()
  where id = r.id
  returning * into r;

  select tarif into v_tarif from public.lignes where id = v.ligne_id;
  select prenom, nom into v_prenom, v_nom
  from public.profils where id = r.voyageur_id;

  -- la place était déjà comptée à la réservation : places_occupees ne bouge pas
  return jsonb_build_object(
    'reservation_id',    r.id,
    'passage_id',        v.id,
    'etat',              r.etat,
    'voyageur_prenom',   nullif(btrim(v_prenom), ''),
    'voyageur_initiale', upper(left(nullif(btrim(v_nom), ''), 1)),
    'places',            1,
    'tarif',             v_tarif,
    'places_occupees',   v.places_occupees,
    'capacite',          v.capacite
  );
end;
$$;

revoke execute on function public.scanner_reservation(text) from public, anon;
grant  execute on function public.scanner_reservation(text) to authenticated;


-- ---------- C4 / C6 : reservations_du_passage ----------
create function public.reservations_du_passage(p_passage_id uuid)
returns table (
  id                uuid,
  etat              public.etat_reservation,
  date_expiration   timestamptz,
  voyageur_prenom   text,
  voyageur_initiale text
)
language plpgsql stable security definer set search_path = ''
as $$
begin
  if not public._peut_gerer(p_passage_id) then
    raise exception 'ACCES_REFUSE';
  end if;

  return query
    select r.id,
           r.etat,
           r.date_expiration,
           nullif(btrim(pr.prenom), ''),
           upper(left(nullif(btrim(pr.nom), ''), 1))
    from public.reservations r
    left join public.profils pr on pr.id = r.voyageur_id
    where r.passage_id = p_passage_id
      and r.etat in ('EN_ATTENTE', 'CONFIRMEE')
    order by r.etat, r.date_expiration;   -- EN_ATTENTE d'abord, la plus proche en tête
end;
$$;

revoke execute on function public.reservations_du_passage(uuid) from public, anon;
grant  execute on function public.reservations_du_passage(uuid) to authenticated;
