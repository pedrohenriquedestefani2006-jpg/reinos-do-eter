create or replace function public.eter_get_coop_battle(p_room_id uuid)
returns jsonb
language sql
security invoker
set search_path=''
as $$ select private.eter_get_coop_battle(p_room_id) $$;
revoke all on function public.eter_get_coop_battle(uuid) from public,anon;
grant execute on function public.eter_get_coop_battle(uuid) to authenticated;