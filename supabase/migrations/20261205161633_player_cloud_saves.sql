create table if not exists public.eter_player_saves (
 user_id uuid primary key references auth.users(id) on delete cascade,
 save_data jsonb not null check (jsonb_typeof(save_data) = 'object'),
 schema_version integer not null default 1 check (schema_version between 1 and 100),
 updated_at timestamptz not null default now(),
 constraint eter_player_saves_payload_size check (pg_catalog.octet_length(save_data::text) <= 250000)
);
alter table public.eter_player_saves enable row level security;
revoke all on public.eter_player_saves from authenticated, anon, public;
grant select, insert, update on public.eter_player_saves to authenticated;
drop policy if exists "Players can read their own save" on public.eter_player_saves;
create policy "Players can read their own save"
 on public.eter_player_saves for select to authenticated
 using ((select auth.uid()) = user_id);
drop policy if exists "Players can create their own save" on public.eter_player_saves;
create policy "Players can create their own save"
 on public.eter_player_saves for insert to authenticated
 with check ((select auth.uid()) = user_id);
drop policy if exists "Players can update their own save" on public.eter_player_saves;
create policy "Players can update their own save"
 on public.eter_player_saves for update to authenticated
 using ((select auth.uid()) = user_id)
 with check ((select auth.uid()) = user_id);
create index if not exists eter_player_saves_updated_at_idx
 on public.eter_player_saves(updated_at desc);