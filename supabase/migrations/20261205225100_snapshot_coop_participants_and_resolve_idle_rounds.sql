create table public.eter_coop_participants (
 battle_id uuid not null references public.eter_coop_battles(id) on delete cascade,
 user_id uuid not null references auth.users(id) on delete cascade,
 joined_at timestamptz not null default now(),
 primary key (battle_id,user_id)
);
alter table public.eter_coop_participants enable row level security;
revoke all on public.eter_coop_participants from anon,authenticated;

create or replace function private.eter_resolve_coop_round(p_battle_id uuid)
returns void language plpgsql security definer set search_path=''
as $$
declare b public.eter_coop_battles%rowtype; n integer; a integer; s integer; d integer; incoming integer;
begin
 select * into b from public.eter_coop_battles where id=p_battle_id for update;
 if not found or b.status<>'active' then return; end if;
 select count(*)::integer into n from public.eter_coop_participants where battle_id=b.id;
 if n<2 then update public.eter_coop_battles set status='defeat',party_hp=0,updated_at=now() where id=b.id; return; end if;
 select count(*)::integer into a from public.eter_coop_actions where battle_id=b.id and round_number=b.round_number;
 if a<n and b.updated_at>now()-interval '60 seconds' then return; end if;
 if a<n then
  insert into public.eter_coop_actions(battle_id,round_number,user_id,action,damage)
  select b.id,b.round_number,p.user_id,'guard',0 from public.eter_coop_participants p
  where p.battle_id=b.id and not exists(select 1 from public.eter_coop_actions x where x.battle_id=b.id and x.round_number=b.round_number and x.user_id=p.user_id)
  on conflict(battle_id,round_number,user_id) do nothing;
 end if;
 select count(*) filter(where action='strike')::integer,coalesce(sum(damage),0)::integer into s,d
 from public.eter_coop_actions where battle_id=b.id and round_number=b.round_number;
 incoming:=case when s=0 then 2 when s<n then 4 else 8 end;
 update public.eter_coop_battles set
  boss_hp=greatest(0,boss_hp-d),party_hp=greatest(0,party_hp-incoming),
  status=case when boss_hp-d<=0 then 'victory' when party_hp-incoming<=0 then 'defeat' else 'active' end,
  round_number=case when boss_hp-d<=0 or party_hp-incoming<=0 then round_number else round_number+1 end,
  updated_at=now() where id=b.id;
end
$$;
revoke all on function private.eter_resolve_coop_round(uuid) from public,anon,authenticated;

create or replace function private.eter_coop_snapshot(p_battle_id uuid)
returns jsonb language plpgsql security definer set search_path=''
as $$
declare b public.eter_coop_battles%rowtype; n integer; a integer; mine text;
begin
 if auth.uid() is null then raise exception 'Authentication required'; end if;
 if not exists(select 1 from public.eter_coop_participants p where p.battle_id=p_battle_id and p.user_id=auth.uid()) then raise exception 'Battle not found or access denied'; end if;
 perform private.eter_resolve_coop_round(p_battle_id);
 select * into b from public.eter_coop_battles where id=p_battle_id;
 if not found then raise exception 'Battle not found or access denied'; end if;
 select count(*)::integer into n from public.eter_coop_participants where battle_id=b.id;
 select count(*)::integer into a from public.eter_coop_actions where battle_id=b.id and round_number=b.round_number;
 select x.action into mine from public.eter_coop_actions x where x.battle_id=b.id and x.round_number=b.round_number and x.user_id=auth.uid();
 return pg_catalog.jsonb_build_object('id',b.id,'room_id',b.room_id,'boss_id',b.boss_id,'status',b.status,'boss_hp',b.boss_hp,'boss_max_hp',b.boss_max_hp,'party_hp',b.party_hp,'round_number',b.round_number,'player_count',n,'actions_received',a,'my_action',mine,'updated_at',b.updated_at);
end
$$;
revoke all on function private.eter_coop_snapshot(uuid) from public,anon;
grant execute on function private.eter_coop_snapshot(uuid) to authenticated;

create or replace function private.eter_start_coop_battle(p_room_id uuid)
returns jsonb language plpgsql security definer set search_path=''
as $$
declare r public.eter_rooms%rowtype; b public.eter_coop_battles%rowtype; n integer; hp integer;
begin
 if auth.uid() is null then raise exception 'Authentication required'; end if;
 select * into r from public.eter_rooms where id=p_room_id for update;
 if not found or not private.eter_is_room_member(p_room_id) then raise exception 'Room not found or access denied'; end if;
 select * into b from public.eter_coop_battles where room_id=p_room_id;
 if found then return private.eter_coop_snapshot(b.id); end if;
 if r.host_id<>auth.uid() then raise exception 'Only the room host can start the raid'; end if;
 if r.status<>'waiting' then raise exception 'This room is not available to start a raid'; end if;
 select count(*)::integer into n from public.eter_room_members where room_id=p_room_id;
 if n<2 then raise exception 'At least two players are required to start a cooperative raid'; end if;
 hp:=160*n*10;
 insert into public.eter_coop_battles(room_id,started_by,boss_hp,boss_max_hp) values(p_room_id,auth.uid(),hp,hp) returning * into b;
 insert into public.eter_coop_participants(battle_id,user_id) select b.id,m.user_id from public.eter_room_members m where m.room_id=p_room_id;
 update public.eter_rooms set status='in_game' where id=p_room_id;
 return private.eter_coop_snapshot(b.id);
end
$$;
revoke all on function private.eter_start_coop_battle(uuid) from public,anon;
grant execute on function private.eter_start_coop_battle(uuid) to authenticated;

create or replace function private.eter_submit_coop_action(p_battle_id uuid,p_action text)
returns jsonb language plpgsql security definer set search_path=''
as $$
declare b public.eter_coop_battles%rowtype;
begin
 if auth.uid() is null then raise exception 'Authentication required'; end if;
 if p_action not in ('strike','guard') then raise exception 'Invalid cooperative action'; end if;
 select * into b from public.eter_coop_battles where id=p_battle_id for update;
 if not found or b.status<>'active' then raise exception 'Battle not found or already ended'; end if;
 if not exists(select 1 from public.eter_coop_participants p where p.battle_id=b.id and p.user_id=auth.uid()) then raise exception 'You are not a participant in this battle'; end if;
 if exists(select 1 from public.eter_coop_actions x where x.battle_id=b.id and x.round_number=b.round_number and x.user_id=auth.uid()) then raise exception 'You have already acted this round'; end if;
 insert into public.eter_coop_actions(battle_id,round_number,user_id,action,damage) values(b.id,b.round_number,auth.uid(),p_action,case when p_action='strike' then 160 else 0 end);
 update public.eter_coop_battles set updated_at=now() where id=b.id;
 perform private.eter_resolve_coop_round(b.id);
 return private.eter_coop_snapshot(b.id);
end
$$;
revoke all on function private.eter_submit_coop_action(uuid,text) from public,anon;
grant execute on function private.eter_submit_coop_action(uuid,text) to authenticated;

create or replace function private.eter_get_coop_battle(p_room_id uuid)
returns jsonb language plpgsql security definer set search_path=''
as $$
declare bid uuid;
begin
 if auth.uid() is null then raise exception 'Authentication required'; end if;
 select b.id into bid from public.eter_coop_battles b join public.eter_coop_participants p on p.battle_id=b.id where b.room_id=p_room_id and p.user_id=auth.uid();
 if bid is null then return null; end if;
 return private.eter_coop_snapshot(bid);
end
$$;
revoke all on function private.eter_get_coop_battle(uuid) from public,anon;
grant execute on function private.eter_get_coop_battle(uuid) to authenticated;

create or replace function public.eter_get_coop_battle(p_room_id uuid)
returns jsonb language sql stable security invoker set search_path=''
as $$ select private.eter_get_coop_battle(p_room_id) $$;
revoke all on function public.eter_get_coop_battle(uuid) from public,anon;
grant execute on function public.eter_get_coop_battle(uuid) to authenticated;