-- ZapRechaj : base de données (Supabase / Postgres)

-- Qui a le droit de modifier le site
create table if not exists public.admins (
  email text primary key
);

-- Fonction de contrôle, dans un schéma privé (non exposé par l'API)
create schema if not exists private;
create or replace function private.is_admin()
returns boolean language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.admins where lower(email) = lower(coalesce(auth.jwt() ->> 'email', '')));
$$;
revoke all on function private.is_admin() from public, anon;
grant usage on schema private to authenticated;
grant execute on function private.is_admin() to authenticated;

-- Produits du catalogue
create table if not exists public.products (
  id text primary key,
  name text not null,
  cat text not null check (cat in ('jeux','tiktok','tel','cartes','stock','crypto')),
  kind text not null check (kind in ('id','code','phone','email','wallet')),
  ico text not null default 'card',
  color text not null default '#1f3cff',
  nets text[],
  tags text not null default '',
  note text,
  hot boolean not null default false,
  active boolean not null default true,
  sort integer not null default 0,
  -- liste de packs : [["100+10 diamants", 155], ["310+31 diamants", 470], ...]
  packs jsonb not null default '[]'::jsonb,
  updated_at timestamptz not null default now()
);

-- Réglages du site (une seule ligne)
create table if not exists public.settings (
  id integer primary key default 1 check (id = 1),
  whatsapp text not null default '50946897110',
  promo text not null default '',
  updated_at timestamptz not null default now()
);

alter table public.admins enable row level security;
alter table public.products enable row level security;
alter table public.settings enable row level security;

-- Tout le monde peut lire le catalogue et les réglages
create policy "products_read" on public.products for select to anon, authenticated using (true);
create policy "settings_read" on public.settings for select to anon, authenticated using (true);

-- Seuls les admins peuvent modifier
create policy "products_admin_insert" on public.products for insert to authenticated with check (private.is_admin());
create policy "products_admin_update" on public.products for update to authenticated using (private.is_admin()) with check (private.is_admin());
create policy "products_admin_delete" on public.products for delete to authenticated using (private.is_admin());
create policy "settings_admin_update" on public.settings for update to authenticated using (private.is_admin()) with check (private.is_admin());

-- Un admin connecté peut voir qu'il est admin
create policy "admins_self_read" on public.admins for select to authenticated
  using (lower(email) = lower(coalesce(auth.jwt() ->> 'email', '')));

