create extension if not exists pgcrypto;

create type app_role as enum ('driver', 'administrator');
create type charger_status as enum ('available', 'occupied', 'reserved', 'out_of_service');
create type booking_status as enum ('upcoming', 'completed', 'cancelled');

create table public.users (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null,
  email text not null unique,
  role app_role not null default 'driver',
  account_status text not null default 'active',
  created_at timestamptz not null default now()
);

create table public.stations (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  address text not null,
  latitude double precision,
  longitude double precision,
  description text,
  status text not null default 'active'
);

create table public.chargers (
  id uuid primary key default gen_random_uuid(),
  station_id uuid not null references public.stations(id) on delete cascade,
  charger_code text not null,
  connector_type text not null,
  charging_type text not null check (charging_type in ('AC', 'DC')),
  price_per_kwh numeric(10,2) not null check (price_per_kwh >= 0),
  status charger_status not null default 'available'
);

create table public.vehicles (
  id uuid primary key default gen_random_uuid(),
  driver_id uuid not null references public.users(id) on delete cascade,
  name text not null,
  plate_number text,
  connector_type text,
  battery_capacity_kwh numeric(10,2)
);

create table public.time_slots (
  id uuid primary key default gen_random_uuid(),
  charger_id uuid not null references public.chargers(id) on delete cascade,
  starts_at timestamptz not null,
  ends_at timestamptz not null,
  check (ends_at > starts_at)
);

create table public.bookings (
  id uuid primary key default gen_random_uuid(),
  driver_id uuid not null references public.users(id),
  station_id uuid not null references public.stations(id),
  charger_id uuid not null references public.chargers(id),
  time_slot_id uuid references public.time_slots(id),
  starts_at timestamptz not null,
  ends_at timestamptz not null,
  status booking_status not null default 'upcoming',
  paid boolean not null default false,
  unique (charger_id, starts_at)
);

create table public.payments (
  id uuid primary key default gen_random_uuid(),
  booking_id uuid references public.bookings(id) on delete set null,
  charging_session_id uuid,
  amount numeric(10,2) not null check (amount >= 0),
  method text not null,
  status text not null default 'pending',
  created_at timestamptz not null default now()
);

create table public.charging_sessions (
  id uuid primary key default gen_random_uuid(),
  booking_id uuid references public.bookings(id),
  driver_id uuid not null references public.users(id),
  charger_id uuid not null references public.chargers(id),
  starts_at timestamptz,
  ends_at timestamptz,
  energy_kwh numeric(10,2),
  final_cost numeric(10,2),
  status text not null default 'scheduled'
);

alter table public.payments
  add constraint payment_session_fk
  foreign key (charging_session_id) references public.charging_sessions(id) on delete set null;

alter table public.users enable row level security;
alter table public.vehicles enable row level security;
alter table public.bookings enable row level security;
alter table public.payments enable row level security;
alter table public.charging_sessions enable row level security;
alter table public.stations enable row level security;
alter table public.chargers enable row level security;
alter table public.time_slots enable row level security;

create or replace function public.current_role()
returns app_role language sql stable security definer set search_path = public as
$$ select role from public.users where id = auth.uid() $$;

create policy "users read own profile" on public.users for select using (id = auth.uid() or public.current_role() = 'administrator');
create policy "users update own profile" on public.users for update using (id = auth.uid()) with check (id = auth.uid());
create policy "drivers manage own vehicles" on public.vehicles for all using (driver_id = auth.uid()) with check (driver_id = auth.uid());
create policy "read public station data" on public.stations for select using (true);
create policy "admins manage stations" on public.stations for all using (public.current_role() = 'administrator');
create policy "read public charger data" on public.chargers for select using (true);
create policy "admins manage chargers" on public.chargers for all using (public.current_role() = 'administrator');
create policy "read public time slots" on public.time_slots for select using (true);
create policy "admins manage time slots" on public.time_slots for all using (public.current_role() = 'administrator');
create policy "drivers manage own bookings" on public.bookings for all using (driver_id = auth.uid() or public.current_role() = 'administrator') with check (driver_id = auth.uid() or public.current_role() = 'administrator');
create policy "drivers read own payments" on public.payments for select using (exists (select 1 from public.bookings b where b.id = booking_id and b.driver_id = auth.uid()) or public.current_role() = 'administrator');
create policy "drivers manage own sessions" on public.charging_sessions for all using (driver_id = auth.uid() or public.current_role() = 'administrator') with check (driver_id = auth.uid() or public.current_role() = 'administrator');
