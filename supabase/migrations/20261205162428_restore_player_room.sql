create or replace function private.eter_get_my_room()
returns table(room_id uuid,room_code text,status text,player_count integer,max_players integer,created_at timestamptz)
language sql
stable
security definer
set search_path = ''
as $$
 select r.id,r.code,r.status,pg_catalog.count(m.user_id)::integer,r.max_players::integer,r.created_at
 from public.eter_rooms r
 join public.eter_room_members mine on mine.room_id=r.id and mine.user_id=auth.uid()
 left join public.eter_room_members m on m.room_id=r.id
 where auth.uid() is not null
 group by r.id
 limit 1
$$;
revoke all on function private.eter_get_my_room() from public, anon;
grant execute on function private.eter_get_my_room() to authenticated;

create or replace function public.eter_get_my_room()
returns table(room_id uuid,room_code text,status text,player_count integer,max_players integer,created_at timestamptz)
language sql
security invoker
set search_path = ''
as $$ select * from private.eter_get_my_room() $$;
revoke all on function public.eter_get_my_room() from public, anon;
grant execute on function public.eter_get_my_room() to authenticated;