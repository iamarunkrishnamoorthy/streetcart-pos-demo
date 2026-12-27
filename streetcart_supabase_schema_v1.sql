-- StreetCart POS: Supabase starter schema
-- Run this in Supabase Dashboard > SQL Editor after enabling Phone auth.

create table if not exists public.seller_profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  mobile_number text unique,
  shop_name text not null default 'My Shop',
  logo text not null default '🥣',
  brand_color text not null default '#7047eb',
  language text not null default 'en',
  upi_id text,
  shop_open boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.menu_items (
  id uuid primary key default gen_random_uuid(),
  seller_id uuid not null references auth.users(id) on delete cascade,
  item_name text not null,
  price numeric(10,2) not null check (price > 0),
  emoji text not null default '🍽️',
  item_color text not null default '#eee9ff',
  is_available boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.orders (
  id uuid primary key default gen_random_uuid(),
  seller_id uuid not null references auth.users(id) on delete cascade,
  order_number text not null,
  items jsonb not null default '[]'::jsonb,
  total numeric(10,2) not null check (total >= 0),
  payment_method text not null check (payment_method in ('UPI','Cash')),
  payment_status text not null default 'pending',
  created_at timestamptz not null default now(),
  unique (seller_id, order_number)
);

alter table public.seller_profiles enable row level security;
alter table public.menu_items enable row level security;
alter table public.orders enable row level security;

drop policy if exists "seller reads own profile" on public.seller_profiles;
create policy "seller reads own profile" on public.seller_profiles for select to authenticated using (user_id = auth.uid());
drop policy if exists "seller updates own profile" on public.seller_profiles;
create policy "seller updates own profile" on public.seller_profiles for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
drop policy if exists "seller inserts own profile" on public.seller_profiles;
create policy "seller inserts own profile" on public.seller_profiles for insert to authenticated with check (user_id = auth.uid());

drop policy if exists "seller manages own menu" on public.menu_items;
create policy "seller manages own menu" on public.menu_items for all to authenticated using (seller_id = auth.uid()) with check (seller_id = auth.uid());

drop policy if exists "seller manages own orders" on public.orders;
create policy "seller manages own orders" on public.orders for all to authenticated using (seller_id = auth.uid()) with check (seller_id = auth.uid());
