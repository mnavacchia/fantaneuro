-- Fantaneuro Europa: schema per Supabase. Incolla tutto nello SQL Editor e premi Run.
create table if not exists public.profiles(id uuid primary key references auth.users on delete cascade, email text unique not null, name text, team int not null, role text not null default 'coach');
create table if not exists public.invites(email text primary key, team int not null);
create table if not exists public.league_state(id text primary key, data jsonb not null, updated_at timestamptz default now());
create table if not exists public.team_state(team int primary key, data jsonb not null, updated_at timestamptz default now());

alter table public.profiles enable row level security;
alter table public.invites enable row level security;
alter table public.league_state enable row level security;
alter table public.team_state enable row level security;

create or replace function public.is_admin() returns boolean language sql stable security definer set search_path=public as
$$ select exists(select 1 from public.profiles where id=auth.uid() and role='admin') $$;
create or replace function public.my_team() returns int language sql stable security definer set search_path=public as
$$ select team from public.profiles where id=auth.uid() $$;

-- Lettura: solo utenti con account registrato
create policy "read profiles" on public.profiles for select to authenticated using (true);
create policy "read league" on public.league_state for select to authenticated using (true);
create policy "read teams" on public.team_state for select to authenticated using (true);
create policy "read invites" on public.invites for select to authenticated using (public.is_admin());
-- Scrittura: l'organizzatore tutto; l'allenatore solo la propria squadra
create policy "admin league" on public.league_state for all to authenticated using (public.is_admin()) with check (public.is_admin());
create policy "own team" on public.team_state for all to authenticated using (public.is_admin() or team=public.my_team()) with check (public.is_admin() or team=public.my_team());
create policy "admin invites" on public.invites for all to authenticated using (public.is_admin()) with check (public.is_admin());
create policy "admin profiles" on public.profiles for update to authenticated using (public.is_admin());
create policy "admin del profiles" on public.profiles for delete to authenticated using (public.is_admin());

-- Alla registrazione: serve un invito (o essere l'email dell'organizzatore, vedi sotto)
create or replace function public.handle_new_user() returns trigger language plpgsql security definer set search_path=public as $$
declare inv public.invites%rowtype; first_admin boolean;
begin
  select * into inv from public.invites where lower(email)=lower(new.email);
  if found then
    insert into public.profiles(id,email,name,team,role) values(new.id,lower(new.email),coalesce(new.raw_user_meta_data->>'name',''),inv.team,'coach');
    delete from public.invites where email=inv.email;
  elsif not exists(select 1 from public.profiles) then
    insert into public.profiles(id,email,name,team,role) values(new.id,lower(new.email),coalesce(new.raw_user_meta_data->>'name',''),0,'admin');
  else
    raise exception 'Registrazione senza invito';
  end if;
  return new;
end $$;
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users for each row execute function public.handle_new_user();

alter publication supabase_realtime add table public.league_state, public.team_state, public.profiles, public.invites;
-- Il PRIMO account che si registra diventa organizzatore (squadra 0). Gli altri entrano solo con invito.
