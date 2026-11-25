-- Simeulue Jejak: initial public content schema
-- Target: Supabase/PostgreSQL. Jalankan pada project staging terlebih dahulu.

create extension if not exists pgcrypto;

create table if not exists public.destinations (
  id uuid primary key default gen_random_uuid(),
  slug text not null unique,
  name text not null,
  description text not null default '',
  category text not null check (
    category in ('alam', 'pantai', 'budaya', 'sejarah', 'kuliner', 'lainnya')
  ),
  latitude double precision not null check (latitude between -90 and 90),
  longitude double precision not null check (longitude between -180 and 180),
  opening_hours jsonb,
  price_range text,
  contact text,
  access_status text not null default 'terbuka' check (
    access_status in (
      'terbuka', 'bermusim', 'perlu_panduan', 'akses_terbatas', 'ditutup'
    )
  ),
  source_url text,
  source_note text,
  verified_by text,
  verified_at timestamptz,
  version integer not null default 1 check (version > 0),
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint destinations_source_present check (
    source_url is not null or source_note is not null
  )
);

create table if not exists public.destination_tags (
  destination_id uuid not null references public.destinations(id) on delete cascade,
  tag text not null,
  primary key (destination_id, tag)
);

create table if not exists public.destination_images (
  id uuid primary key default gen_random_uuid(),
  destination_id uuid not null references public.destinations(id) on delete cascade,
  path_or_url text not null,
  caption text,
  sort_order integer not null default 0,
  created_at timestamptz not null default now()
);

create table if not exists public.travel_edges (
  from_id uuid not null references public.destinations(id) on delete cascade,
  to_id uuid not null references public.destinations(id) on delete cascade,
  mode text not null check (mode in ('motor', 'mobil', 'jalan_kaki', 'kapal')),
  duration_min integer not null check (duration_min > 0),
  distance_km double precision not null check (distance_km >= 0),
  verified_at timestamptz,
  source text,
  notes text,
  primary key (from_id, to_id, mode),
  constraint travel_edges_no_self check (from_id <> to_id)
);

create table if not exists public.offline_regions (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  bounds jsonb not null,
  zoom_min integer not null check (zoom_min between 0 and 22),
  zoom_max integer not null check (zoom_max between 0 and 22),
  estimated_size_mb integer not null default 0 check (estimated_size_mb >= 0),
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint offline_regions_zoom_order check (zoom_min <= zoom_max)
);

-- Keep updated_at in sync on every server-side update.
create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists destinations_set_updated_at on public.destinations;
create trigger destinations_set_updated_at
before update on public.destinations
for each row execute function public.set_updated_at();

drop trigger if exists offline_regions_set_updated_at on public.offline_regions;
create trigger offline_regions_set_updated_at
before update on public.offline_regions
for each row execute function public.set_updated_at();

-- Indexes for actual query patterns: delta sync and catalog filtering.
create index if not exists destinations_active_updated_at_idx
  on public.destinations (is_active, updated_at);
create index if not exists destinations_category_idx
  on public.destinations (category) where is_active = true;
create index if not exists destination_images_destination_idx
  on public.destination_images (destination_id, sort_order);

-- Row Level Security: public read only, published rows only.
alter table public.destinations enable row level security;
alter table public.destination_tags enable row level security;
alter table public.destination_images enable row level security;
alter table public.travel_edges enable row level security;
alter table public.offline_regions enable row level security;

drop policy if exists "public read destinations" on public.destinations;
create policy "public read destinations"
on public.destinations for select
to anon, authenticated
using (is_active = true);

drop policy if exists "public read destination tags" on public.destination_tags;
create policy "public read destination tags"
on public.destination_tags for select
to anon, authenticated
using (exists (
  select 1 from public.destinations d
  where d.id = destination_id and d.is_active = true
));

drop policy if exists "public read destination images" on public.destination_images;
create policy "public read destination images"
on public.destination_images for select
to anon, authenticated
using (exists (
  select 1 from public.destinations d
  where d.id = destination_id and d.is_active = true
));

drop policy if exists "public read travel edges" on public.travel_edges;
create policy "public read travel edges"
on public.travel_edges for select
to anon, authenticated
using (exists (
  select 1 from public.destinations d
  where d.id = from_id and d.is_active = true
));

drop policy if exists "public read offline regions" on public.offline_regions;
create policy "public read offline regions"
on public.offline_regions for select
to anon, authenticated
using (is_active = true);
