create table public.eter_coop_battles (
  id uuid primary key default gen_random_uuid(),
  room_id uuid not null unique references public.eter_rooms(id) on delete cascade,
  boss_id text not null default 'rift-colossus' check (boss_id = 'rift-colossus'),
  status text not null default 'active' check (status in ('active','victory','defeat')),
  boss_hp integer not null default 6000 check (boss_hp >= 0),
  boss_max_hp integer not null default 6000 check (boss_max_hp > 0),
  party_hp integer not null default 100 check (party_hp between 0 and 100),
  round_number integer not null default 1 check (round_number > 0),
  started_by uuid not null references auth.users(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.eter_coop_actions (
  battle_id uuid not null references public.eter_coop_battles(id) on delete cascade,
  round_number integer not null check (round_number > 0),
  user_id uuid not null references auth.users(id) on delete cascade,
  action text not null check (action in ('strike','guard')),
  damage integer not null check (damage between 0 and 160),
  created_at timestamptz not null default now(),
  primary key (battle_id, round_number, user_id)
);

alter table public.eter_coop_battles enable row level security;
alter table public.eter_coop_actions enable row level security;
revoke all on public.eter_coop_battles, public.eter_coop_actions from anon, authenticated;
grant select on public.eter_coop_battles to authenticated;

create or replace function private.eter_is_room_member(p_room_id uuid)
returns boolean language sql stable security definer set search_path = ''
as $$
  select auth.uid() is not null and exists (
    select 1 from public.eter_room_members m
    where m.room_id = p_room_id and m.user_id = auth.uid()
  )
$$;
revoke all on function private.eter_is_room_member(uuid) from public, anon;
grant execute on function private.eter_is_room_member(uuid) to authenticated;

create policy "Room members can read cooperative battle state"
on public.eter_coop_battles for select to authenticated
using (private.eter_is_room_member(room_id));

create or replace function private.eter_coop_snapshot(p_battle_id uuid)
returns jsonb language plpgsql stable security definer set search_path = ''
as $$
declare
  b public.eter_coop_battles%rowtype;
  member_total integer;
  action_total integer;
  my_action text;
begin
  if auth.uid() is null then raise exception 'Authentication required'; end if;
  select * into b from public.eter_coop_battles where id = p_battle_id;
  if not found or not private.eter_is_room_member(b.room_id) then
    raise exception 'Battle not found or access denied';
  end if;
  select count(*)::integer into member_total from public.eter_room_members where room_id = b.room_id;
  select count(*)::integer into action_total from public.eter_coop_actions
    where battle_id = b.id and round_number = b.round_number;
  select a.action into my_action from public.eter_coop_actions a
    where a.battle_id = b.id and a.round_number = b.round_number and a.user_id = auth.uid();
  return pg_catalog.jsonb_build_object(
    'id', b.id, 'room_id', b.room_id, 'boss_id', b.boss_id, 'status', b.status,
    'boss_hp', b.boss_hp, 'boss_max_hp', b.boss_max_hp, 'party_hp', b.party_hp,
    'round_number', b.round_number, 'player_count', member_total,
    'actions_received', action_total, 'my_action', my_action,
    'updated_at', b.updated_at
  );
end
$$;
revoke all on function private.eter_coop_snapshot(uuid) from public, anon;
grant execute on function private.eter_coop_snapshot(uuid) to authenticated;

create or replace function private.eter_start_coop_battle(p_room_id uuid)
returns jsonb language plpgsql security definer set search_path = ''
as $$
declare
  r public.eter_rooms%rowtype;
  b public.eter_coop_battles%rowtype;
  member_total integer;
begin
  if auth.uid() is null then raise exception 'Authentication required'; end if;
  select * into r from public.eter_rooms where id = p_room_id for update;
  if not found or not private.eter_is_room_member(p_room_id) then
    raise exception 'Room not found or access denied';
  end if;
  select * into b from public.eter_coop_battles where room_id = p_room_id;
  if found then return private.eter_coop_snapshot(b.id); end if;
  if r.host_id <> auth.uid() then raise exception 'Only the room host can start the raid'; end if;
  if r.status <> 'waiting' then raise exception 'This room is not available to start a raid'; end if;
  select count(*)::integer into member_total from public.eter_room_members where room_id = p_room_id;
  if member_total < 2 then raise exception 'At least two players are required to start a cooperative raid'; end if;
  insert into public.eter_coop_battles(room_id, started_by) values (p_room_id, auth.uid()) returning * into b;
  update public.eter_rooms set status='playing' where id=p_room_id;
  return private.eter_coop_snapshot(b.id);
end
$$;
revoke all on function private.eter_start_coop_battle(uuid) from public, anon;
grant execute on function private.eter_start_coop_battle(uuid) to authenticated;

create or replace function private.eter_get_coop_battle(p_room_id uuid)
returns jsonb language plpgsql stable security definer set search_path = ''
as $$
declare battle_id uuid;
begin
  if auth.uid() is null or not private.eter_is_room_member(p_room_id) then
    raise exception 'Room not found or access denied';
  end if;
  select id into battle_id from public.eter_coop_battles where room_id = p_room_id;
  if battle_id is null then return null; end if;
  return private.eter_coop_snapshot(battle_id);
end
$$;
revoke all on function private.eter_get_coop_battle(uuid) from public, anon;
grant execute on function private.eter_get_coop_battle(uuid) to authenticated;

create or replace function private.eter_submit_coop_action(p_battle_id uuid, p_action text)
returns jsonb language plpgsql security definer set search_path = ''
as $$
declare
  b public.eter_coop_battles%rowtype;
  member_total integer;
  action_total integer;
  strike_total integer;
  damage_total integer;
begin
  if auth.uid() is null then raise exception 'Authentication required'; end if;
  if p_action not in ('strike','guard') then raise exception 'Invalid cooperative action'; end if;
  select * into b from public.eter_coop_battles where id = p_battle_id for update;
  if not found or not private.eter_is_room_member(b.room_id) then
    raise exception 'Battle not found or access denied';
  end if;
  if b.status <> 'active' then raise exception 'This cooperative battle has ended'; end if;
  if exists (select 1 from public.eter_coop_actions a where a.battle_id=b.id and a.round_number=b.round_number and a.user_id=auth.uid()) then
    raise exception 'You have already acted this round';
  end if;
  insert into public.eter_coop_actions(battle_id,round_number,user_id,action,damage)
  values (b.id,b.round_number,auth.uid(),p_action,case when p_action='strike' then 160 else 0 end);
  select count(*)::integer, coalesce(sum(damage),0)::integer,
         count(*) filter (where action='strike')::integer
    into action_total, damage_total, strike_total
    from public.eter_coop_actions where battle_id=b.id and round_number=b.round_number;
  select count(*)::integer into member_total from public.eter_room_members where room_id=b.room_id;
  if member_total > 0 and action_total >= member_total then
    update public.eter_coop_battles
      set boss_hp=greatest(0,boss_hp-damage_total),
          party_hp=greatest(0,party_hp-case when strike_total=0 then 2 else 8 end),
          status=case when boss_hp-damage_total <= 0 then 'victory'
                      when party_hp-case when strike_total=0 then 2 else 8 end <= 0 then 'defeat'
                      else 'active' end,
          round_number=case when boss_hp-damage_total <= 0 or party_hp-case when strike_total=0 then 2 else 8 end <= 0
                           then round_number else round_number+1 end,
          updated_at=now()
      where id=b.id returning * into b;
  else
    update public.eter_coop_battles set updated_at=now() where id=b.id returning * into b;
  end if;
  return private.eter_coop_snapshot(b.id);
end
$$;
revoke all on function private.eter_submit_coop_action(uuid,text) from public, anon;
grant execute on function private.eter_submit_coop_action(uuid,text) to authenticated;

create or replace function public.eter_start_coop_battle(p_room_id uuid)
returns jsonb language sql security invoker set search_path = ''
as $$ select private.eter_start_coop_battle(p_room_id) $$;
create or replace function public.eter_get_coop_battle(p_room_id uuid)
returns jsonb language sql stable security invoker set search_path = ''
as $$ select private.eter_get_coop_battle(p_room_id) $$;
create or replace function public.eter_submit_coop_action(p_battle_id uuid,p_action text)
returns jsonb language sql security invoker set search_path = ''
as $$ select private.eter_submit_coop_action(p_battle_id,p_action) $$;
revoke all on function public.eter_start_coop_battle(uuid), public.eter_get_coop_battle(uuid), public.eter_submit_coop_action(uuid,text) from public, anon;
grant execute on function public.eter_start_coop_battle(uuid), public.eter_get_coop_battle(uuid), public.eter_submit_coop_action(uuid,text) to authenticated;

do $$
begin
  if not exists (
    select 1 from pg_catalog.pg_publication_tables
    where pubname='supabase_realtime' and schemaname='public' and tablename='eter_coop_battles'
  ) then
    alter publication supabase_realtime add table public.eter_coop_battles;
  end if;
end
$$;
