create schema if not exists private;
revoke all on schema private from public, anon;
grant usage on schema private to authenticated;

alter function public.eter_create_room(text) set schema private;
alter function public.eter_join_room(text,text) set schema private;
alter function public.eter_leave_room(uuid) set schema private;
alter function public.eter_list_open_rooms() set schema private;

revoke all on function private.eter_create_room(text),private.eter_join_room(text,text),private.eter_leave_room(uuid),private.eter_list_open_rooms() from public, anon;
grant execute on function private.eter_create_room(text),private.eter_join_room(text,text),private.eter_leave_room(uuid),private.eter_list_open_rooms() to authenticated;

create or replace function public.eter_create_room(p_display_name text default 'Guardião')
returns table(room_id uuid,room_code text,player_count integer,max_players integer)
language sql
security invoker
set search_path = ''
as $$ select * from private.eter_create_room($1) $$;

create or replace function public.eter_join_room(p_code text,p_display_name text default 'Guardião')
returns table(room_id uuid,room_code text,player_count integer,max_players integer)
language sql
security invoker
set search_path = ''
as $$ select * from private.eter_join_room($1,$2) $$;

create or replace function public.eter_leave_room(p_room_id uuid)
returns boolean
language sql
security invoker
set search_path = ''
as $$ select private.eter_leave_room($1) $$;

create or replace function public.eter_list_open_rooms()
returns table(id uuid,code text,status text,player_count integer,max_players integer,created_at timestamptz)
language sql
security invoker
set search_path = ''
as $$ select * from private.eter_list_open_rooms() $$;

revoke all on function public.eter_create_room(text),public.eter_join_room(text,text),public.eter_leave_room(uuid),public.eter_list_open_rooms() from public,anon;
grant execute on function public.eter_create_room(text),public.eter_join_room(text,text),public.eter_leave_room(uuid),public.eter_list_open_rooms() to authenticated;