-- Harden RPC execution against search_path shadowing and enforce one active room per player.
create unique index if not exists eter_room_members_one_room_per_user_idx
 on public.eter_room_members(user_id);

create or replace function public.eter_create_room(p_display_name text default 'Guardião')
returns table(room_id uuid,room_code text,player_count integer,max_players integer)
language plpgsql
security definer
set search_path = ''
as $$
declare
 v_user uuid := auth.uid();
 v_room uuid;
 v_code text;
 v_name text;
begin
 if v_user is null then raise exception 'Faça login para criar uma sala.'; end if;
 if exists(select 1 from public.eter_room_members m where m.user_id=v_user) then
  raise exception 'Você já está em uma sala. Saia dela antes de criar outra.';
 end if;
 v_name := pg_catalog.left(pg_catalog.regexp_replace(pg_catalog.coalesce(p_display_name,'Guardião'),'[<>]','','g'),20);
 if pg_catalog.char_length(pg_catalog.btrim(v_name))=0 then v_name:='Guardião'; end if;
 loop
  v_code := pg_catalog.upper(pg_catalog.substr(pg_catalog.replace(pg_catalog.gen_random_uuid()::text,'-',''),1,6));
  exit when not exists(select 1 from public.eter_rooms r where r.code=v_code);
 end loop;
 insert into public.eter_rooms(code,host_id) values(v_code,v_user) returning id into v_room;
 insert into public.eter_room_members(room_id,user_id,display_name) values(v_room,v_user,v_name);
 return query select v_room,v_code,1,4;
end
$$;

create or replace function public.eter_join_room(p_code text,p_display_name text default 'Guardião')
returns table(room_id uuid,room_code text,player_count integer,max_players integer)
language plpgsql
security definer
set search_path = ''
as $$
declare
 v_user uuid := auth.uid();
 v_room public.eter_rooms%rowtype;
 v_count integer;
 v_name text;
begin
 if v_user is null then raise exception 'Faça login para entrar em uma sala.'; end if;
 select * into v_room from public.eter_rooms r
  where r.code=pg_catalog.upper(pg_catalog.btrim(p_code)) and r.status='waiting'
  for update;
 if not found then raise exception 'Sala não encontrada ou já iniciada.'; end if;
 if exists(select 1 from public.eter_room_members m where m.user_id=v_user and m.room_id<>v_room.id) then
  raise exception 'Você já está em outra sala. Saia dela antes de entrar nesta.';
 end if;
 v_name := pg_catalog.left(pg_catalog.regexp_replace(pg_catalog.coalesce(p_display_name,'Guardião'),'[<>]','','g'),20);
 if pg_catalog.char_length(pg_catalog.btrim(v_name))=0 then v_name:='Guardião'; end if;
 select pg_catalog.count(*) into v_count from public.eter_room_members m where m.room_id=v_room.id;
 if not exists(select 1 from public.eter_room_members m where m.room_id=v_room.id and m.user_id=v_user) and v_count>=v_room.max_players then
  raise exception 'A sala está cheia.';
 end if;
 insert into public.eter_room_members(room_id,user_id,display_name)
 values(v_room.id,v_user,v_name)
 on conflict(room_id,user_id) do update set display_name=excluded.display_name;
 select pg_catalog.count(*) into v_count from public.eter_room_members m where m.room_id=v_room.id;
 return query select v_room.id,v_room.code,v_count,v_room.max_players::integer;
end
$$;

create or replace function public.eter_leave_room(p_room_id uuid)
returns boolean
language plpgsql
security definer
set search_path = ''
as $$
declare
 v_user uuid := auth.uid();
 v_host uuid;
 v_next uuid;
begin
 if v_user is null then raise exception 'Faça login.'; end if;
 select r.host_id into v_host from public.eter_rooms r where r.id=p_room_id for update;
 if not found then return false; end if;
 delete from public.eter_room_members m where m.room_id=p_room_id and m.user_id=v_user;
 if v_host=v_user then
  select m.user_id into v_next from public.eter_room_members m
   where m.room_id=p_room_id order by m.joined_at limit 1;
  if v_next is null then delete from public.eter_rooms r where r.id=p_room_id;
  else update public.eter_rooms r set host_id=v_next where r.id=p_room_id;
  end if;
 elsif not exists(select 1 from public.eter_room_members m where m.room_id=p_room_id) then
  delete from public.eter_rooms r where r.id=p_room_id;
 end if;
 return true;
end
$$;

create or replace function public.eter_list_open_rooms()
returns table(id uuid,code text,status text,player_count integer,max_players integer,created_at timestamptz)
language sql
stable
security definer
set search_path = ''
as $$
 select r.id,r.code,r.status,pg_catalog.count(m.user_id)::integer,r.max_players::integer,r.created_at
 from public.eter_rooms r
 left join public.eter_room_members m on m.room_id=r.id
 where auth.uid() is not null and r.status='waiting' and r.created_at>pg_catalog.now()-interval '24 hours'
 group by r.id
 order by r.created_at desc
 limit 30
$$;

revoke all on function public.eter_create_room(text),public.eter_join_room(text,text),public.eter_leave_room(uuid),public.eter_list_open_rooms() from public,anon;
grant execute on function public.eter_create_room(text),public.eter_join_room(text,text),public.eter_leave_room(uuid),public.eter_list_open_rooms() to authenticated;
