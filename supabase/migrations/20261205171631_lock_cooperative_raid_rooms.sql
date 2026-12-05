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
  update public.eter_rooms set status='in_game' where id=p_room_id;
  return private.eter_coop_snapshot(b.id);
end
$$;
revoke all on function private.eter_start_coop_battle(uuid) from public, anon;
grant execute on function private.eter_start_coop_battle(uuid) to authenticated;
