-- Sicherungen (Backups) der Website
-- Wie bei den Bewerbungen: RLS OHNE jede Policy -> ueber die oeffentliche API
-- (anon/authenticated) weder les- noch schreibbar. Nur die Edge Function mit
-- dem Service-Role-Key kommt heran.

create table if not exists devries_backups (
  id         uuid primary key default gen_random_uuid(),
  created_at timestamptz not null default now(),
  filename   text not null,
  path       text not null,            -- Pfad im Bucket "backups"
  size_bytes bigint not null default 0,
  kind       text not null default 'manuell',   -- manuell | automatisch | test
  contents   jsonb not null default '{}'::jsonb -- Zaehlung: Seiten, Datensaetze, Dateien
);

create index if not exists devries_backups_created_idx on devries_backups (created_at desc);

alter table devries_backups enable row level security;
-- bewusst KEINE Policy.

-- Privater Bucket fuer die Sicherungsdateien: nur ueber zeitlich begrenzte,
-- signierte Links erreichbar (die Sicherung enthaelt personenbezogene Daten).
insert into storage.buckets (id, name, public)
values ('backups', 'backups', false)
on conflict (id) do nothing;
