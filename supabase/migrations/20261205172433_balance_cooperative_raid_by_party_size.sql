create or replace function private.eter_start_coop_battle(p_room_id uuid)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  r public.eter_rooms%rowtype;
  b public.eter_coop_battles%rowtype;
  member_total integer;
  scaled_boss_hp integer;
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
  scaled_boss_hp := 160 * member_total * 10;
  insert into public.eter_coop_battles(room_id, started_by, boss_hp, boss_max_hp)
    values (p_room_id, auth.uid(), scaled_boss_hp, scaled_boss_hp) returning * into b;
  update public.eter_rooms set status='in_game' where id=p_room_id;
  return private.eter_coop_snapshot(b.id);
end
$$;
revoke all on function private.eter_start_coop_battle(uuid) from public, anon;
grant execute on function private.eter_start_coop_battle(uuid) to authenticated;

create or replace function private.eter_submit_coop_action(p_battle_id uuid, p_action text)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  b public.eter_coop_battles%rowtype;
  member_total integer;
  action_total integer;
  strike_total integer;
  damage_total integer;
  incoming_damage integer;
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
    incoming_damage := case when strike_total=0 then 2 when strike_total<member_total then 4 else 8 end;
    update public.eter_coop_battles
      set boss_hp=greatest(0,boss_hp-damage_total),
          party_hp=greatest(0,party_hp-incoming_damage),
          status=case when boss_hp-damage_total <= 0 then 'victory'
                      when party_hp-incoming_damage <= 0 then 'defeat'
                      else 'active' end,
          round_number=case when boss_hp-damage_total <= 0 or party_hp-incoming_damage <= 0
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