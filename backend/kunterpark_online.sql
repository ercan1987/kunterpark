-- Kunterpark online: Geschenkkästen. Im Supabase-Projekt „games“ ausführen (SQL-Editor).
-- Eigener Bereich je Spiel: Tabellen nur im Schema kunterpark, in public nur die Funktionen kunterpark_*.
-- Gespeichert werden keine Namen, keine freien Texte, keine Geräte- oder Personendaten.
-- Zum Treffen selbst (Realtime-Broadcast) braucht es keine Tabelle.

create schema if not exists kunterpark;
revoke all on schema kunterpark from public, anon, authenticated;
grant usage on schema kunterpark to service_role;

-- Ein Kasten gehört dem, der den geheimen Schlüssel kennt. Gespeichert ist nur dessen Prüfsumme.
create table if not exists kunterpark.boxes (
  box text primary key check (box ~ '^[0-9a-f]{64}$'),
  seen_at timestamptz not null default now()
);
create table if not exists kunterpark.gifts (
  id bigint generated always as identity primary key,
  box text not null references kunterpark.boxes(box) on delete cascade,
  gift jsonb not null check (pg_column_size(gift) < 12000),
  created_at timestamptz not null default now()
);
create index if not exists gifts_box on kunterpark.gifts (box);
create index if not exists gifts_created on kunterpark.gifts (created_at);
alter table kunterpark.boxes enable row level security;
alter table kunterpark.gifts enable row level security;

-- Kasten öffnen oder leeren: liefert alle Geschenke und löscht sie dabei.
create or replace function public.kunterpark_open(secret text)
returns jsonb language plpgsql security definer set search_path = kunterpark, pg_temp as $$
declare
  b text;
  o jsonb;
begin
  if secret is null or secret !~ '^[0-9a-f]{32}$' then
    raise exception 'bad key';
  end if;
  b := encode(sha256(convert_to(secret, 'UTF8')), 'hex');
  if not exists (select 1 from boxes where box = b)
     and (select count(*) from boxes where seen_at > now() - interval '1 minute') > 300 then
    raise exception 'busy';
  end if;
  insert into boxes (box) values (b) on conflict (box) do update set seen_at = now();
  with d as (delete from gifts where gifts.box = b returning gift, created_at)
    select coalesce(jsonb_agg(gift order by created_at), '[]'::jsonb) into o from d;
  -- Aufräumen: Geschenke nach 90 Tagen, unbenutzte Kästen nach einem Jahr
  delete from gifts where created_at < now() - interval '90 days';
  delete from boxes where seen_at < now() - interval '1 year';
  return o;
end $$;

-- Geschenk in einen vorhandenen Kasten legen. Antwort: ok, voll, weg oder spaeter.
create or replace function public.kunterpark_give(target text, present jsonb)
returns text language plpgsql security definer set search_path = kunterpark, pg_temp as $$
begin
  if target is null or target !~ '^[0-9a-f]{64}$' or present is null
     or jsonb_typeof(present) <> 'object' or length(present::text) > 10000 then
    raise exception 'bad gift';
  end if;
  if not exists (select 1 from boxes where box = target) then
    return 'weg';
  end if;
  if (select count(*) from gifts where box = target) >= 20 then
    return 'voll';
  end if;
  if (select count(*) from gifts where created_at > now() - interval '1 minute') >= 200 then
    return 'spaeter';
  end if;
  insert into gifts (box, gift) values (target, present);
  return 'ok';
end $$;

revoke all on all tables in schema kunterpark from public, anon, authenticated;
revoke all on function public.kunterpark_open(text), public.kunterpark_give(text, jsonb) from public;
grant execute on function public.kunterpark_open(text), public.kunterpark_give(text, jsonb) to anon, authenticated;
notify pgrst, 'reload schema';
