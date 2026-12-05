-- Reinos do Éter: authenticated online lobby and room membership.
-- Run this migration in the Supabase SQL editor. Browser clients never use service_role.
create table if not exists public.eter_rooms (
 id uuid primary key default gen_random_uuid(),
 code text not null unique,
 host_id uuid not null references auth.users(id) on delete cascade,
 status text not null default 'waiting' check (status in ('waiting','in_game','closed')),
 max_players smallint not null default 4 check (max_players between 2 and 4),
 created_at timestamptz not null default now()
);
create table if not exists public.eter_room_members (
 room_id uuid not null references public.eter_rooms(id) on delete cascade,
 user_id uuid not null references auth.users(id) on delete cascade,
 display_name text not null check (char_length(display_name) between 1 and 20),
 joined_at timestamptz not null default now(),
 primary key(room_id,user_id)
);
create index if not exists eter_rooms_waiting_created_idx on public.eter_rooms(status,created_at desc);
create index if not exists eter_room_members_user_idx on public.eter_room_members(user_id);
alter table public.eter_rooms enable row level security;
alter table public.eter_room_members enable row level security;
revoke all on public.eter_rooms,public.eter_room_members from anon,authenticated;

create or replace function public.eter_create_room(p_display_name text default 'Guardião')
returns table(room_id uuid,room_code text,player_count integer,max_players integer)
language plpgsql security definer set search_path=public,auth as $$
declare v_user uuid:=auth.uid(); v_room uuid; v_code text; v_name text;
begin
 if v_user is null then raise exception 'Faça login para criar uma sala.'; end if;
 v_name:=left(regexp_replace(coalesce(p_display_name,'Guardião'),'[<>]','','g'),20);
 if char_length(trim(v_name))=0 then v_name:='Guardião'; end if;
 loop
  v_code:=upper(substr(replace(gen_random_uuid()::text,'-',''),1,6));
  exit when not exists(select 1 from eter_rooms r where r.code=v_code);
 end loop;
 insert into eter_rooms(code,host_id) values(v_code,v_user) returning id into v_room;
 insert into eter_room_members(room_id,user_id,display_name) values(v_room,v_user,v_name);
 return query select v_room,v_code,1,4;
end $$;

create or replace function public.eter_join_room(p_code text,p_display_name text default 'Guardião')
returns table(room_id uuid,room_code text,player_count integer,max_players integer)
language plpgsql security definer set search_path=public,auth as $$
declare v_user uuid:=auth.uid(); v_room eter_rooms%rowtype; v_count integer; v_name text;
begin
 if v_user is null then raise exception 'Faça login para entrar em uma sala.'; end if;
 select * into v_room from eter_rooms where code=upper(trim(p_code)) and status='waiting' for update;
 if not found then raise exception 'Sala não encontrada ou já iniciada.'; end if;
 v_name:=left(regexp_replace(coalesce(p_display_name,'Guardião'),'[<>]','','g'),20);
 if char_length(trim(v_name))=0 then v_name:='Guardião'; end if;
 select count(*) into v_count from eter_room_members where eter_room_members.room_id=v_room.id;
 if not exists(select 1 from eter_room_members where eter_room_members.room_id=v_room.id and user_id=v_user) and v_count>=v_room.max_players then raise exception 'A sala está cheia.'; end if;
 insert into eter_room_members(room_id,user_id,display_name) values(v_room.id,v_user,v_name) on conflict(room_id,user_id) do update set display_name=excluded.display_name;
 select count(*) into v_count from eter_room_members where eter_room_members.room_id=v_room.id;
 return query select v_room.id,v_room.code,v_count,v_room.max_players::integer;
end $$;

create or replace function public.eter_leave_room(p_room_id uuid)
returns boolean language plpgsql security definer set search_path=public,auth as $$
declare v_user uuid:=auth.uid(); v_host uuid; v_next uuid;
begin
 if v_user is null then raise exception 'Faça login.'; end if;
 select host_id into v_host from eter_rooms where id=p_room_id for update;
 if not found then return false; end if;
 delete from eter_room_members where room_id=p_room_id and user_id=v_user;
 if v_host=v_user then
  select user_id into v_next from eter_room_members where room_id=p_room_id order by joined_at limit 1;
  if v_next is null then delete from eter_rooms where id=p_room_id;
  else update eter_rooms set host_id=v_next where id=p_room_id;
  end if;
 elsif not exists(select 1 from eter_room_members where room_id=p_room_id) then
  delete from eter_rooms where id=p_room_id;
 end if;
 return true;
end $$;

create or replace function public.eter_list_open_rooms()
returns table(id uuid,code text,status text,player_count integer,max_players integer,created_at timestamptz)
language sql stable security definer set search_path=public,auth as $$
 select r.id,r.code,r.status,count(m.user_id)::integer,r.max_players::integer,r.created_at
 from eter_rooms r left join eter_room_members m on m.room_id=r.id
 where auth.uid() is not null and r.status='waiting' and r.created_at>now()-interval '24 hours'
 group by r.id order by r.created_at desc limit 30
$$;
revoke all on function public.eter_create_room(text),public.eter_join_room(text,text),public.eter_leave_room(uuid),public.eter_list_open_rooms() from public,anon;
grant execute on function public.eter_create_room(text),public.eter_join_room(text,text),public.eter_leave_room(uuid),public.eter_list_open_rooms() to authenticated;
