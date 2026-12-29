create extension if not exists pgcrypto;
create type public.user_role as enum ('student','teacher','admin');
create type public.detection_type as enum ('pest','unhealthy','other');
create table public.profiles (id uuid primary key references auth.users(id) on delete cascade, display_name text not null default 'Utilisateur', role public.user_role not null default 'student', avatar_url text, created_at timestamptz not null default now());
create table public.drones (id uuid primary key default gen_random_uuid(), name text not null, label text not null, description text not null, endurance_min int not null, speed_kmh int not null, camera_mp int not null, rotors int not null, active boolean not null default true);
create table public.farms (id uuid primary key default gen_random_uuid(), name text not null, config jsonb not null default '{}'::jsonb);
create table public.flights (id uuid primary key, user_id uuid not null references auth.users(id) on delete cascade, drone_id uuid references public.drones(id), farm_id uuid references public.farms(id), started_at timestamptz not null, ended_at timestamptz, duration_s int not null default 0, distance_m int not null default 0, battery_start int not null default 64, battery_end int not null default 0, status text not null default 'completed', created_at timestamptz not null default now());
create table public.detections (id uuid primary key default gen_random_uuid(), flight_id uuid not null references public.flights(id) on delete cascade, type public.detection_type not null, field_name text not null, position jsonb not null default '{}'::jsonb, detected_at timestamptz not null default now());
create table public.announcements (id uuid primary key default gen_random_uuid(), title text not null, name text not null, message text not null, month int not null default 12, day int not null default 30, enabled boolean not null default true, max_particles int not null default 150, sound boolean not null default false);
insert into public.announcements(title,name,message) values ('Joyeux anniversaire !','Monsieur Gaëtan MVIBUNDULU','Toute l’équipe Brigi+ Scan vous souhaite une merveilleuse journée.');


insert into public.drones(name,label,description,endurance_min,speed_kmh,camera_mp,rotors) values
('Sparrow S4','Light','Agile et précis pour les petites parcelles.',28,42,24,4),
('Kestrel H6','Balanced','Six rotors and a multispectral eye',38,64,48,6),
('Condor X8','Big farms','Maps whole farms in one go',45,50,61,8);
insert into public.farms(name,config) values ('Brigi Demo Farm','{"fields":[{"name":"North Wheat","type":"Wheat"}],"anomalies":[{"type":"pest","field_name":"North Wheat"},{"type":"unhealthy","field_name":"North Wheat"}]}'::jsonb);

alter table public.profiles enable row level security; alter table public.drones enable row level security; alter table public.farms enable row level security; alter table public.flights enable row level security; alter table public.detections enable row level security; alter table public.announcements enable row level security;
create or replace function public.is_teacher() returns boolean language sql stable security definer set search_path=public as $$ select exists(select 1 from profiles where id=auth.uid() and role in ('teacher','admin')); $$;
create policy "profile owner read" on profiles for select using (id=auth.uid() or public.is_teacher()); create policy "profile owner write" on profiles for all using (id=auth.uid()) with check (id=auth.uid());
create policy "catalog public read" on drones for select using (active=true); create policy "farms public read" on farms for select using (true); create policy "announcements public read" on announcements for select using (enabled=true);
create policy "flight owner or teacher read" on flights for select using (user_id=auth.uid() or public.is_teacher()); create policy "flight owner insert" on flights for insert with check (user_id=auth.uid()); create policy "flight owner delete" on flights for delete using (user_id=auth.uid());
create policy "detection owner or teacher read" on detections for select using (exists(select 1 from flights f where f.id=flight_id and (f.user_id=auth.uid() or public.is_teacher()))); create policy "detection owner insert" on detections for insert with check (exists(select 1 from flights f where f.id=flight_id and f.user_id=auth.uid()));
create or replace function public.handle_new_user() returns trigger language plpgsql security definer set search_path=public as $$ begin insert into public.profiles(id,display_name) values(new.id,coalesce(new.raw_user_meta_data->>'display_name','Utilisateur')); return new; end; $$;
create trigger on_auth_user_created after insert on auth.users for each row execute procedure public.handle_new_user();
