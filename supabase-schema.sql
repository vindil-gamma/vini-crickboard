create table if not exists public.crickboard_data (
  user_id uuid primary key references auth.users (id) on delete cascade,
  data jsonb not null default '{"matches":[],"teams":[],"stats":{},"series":[]}'::jsonb,
  updated_at timestamptz not null default now()
);

alter table public.crickboard_data enable row level security;

drop policy if exists "Users can read their own crickboard data" on public.crickboard_data;
create policy "Users can read their own crickboard data"
  on public.crickboard_data for select to authenticated
  using ((select auth.uid()) = user_id);

drop policy if exists "Users can create their own crickboard data" on public.crickboard_data;
create policy "Users can create their own crickboard data"
  on public.crickboard_data for insert to authenticated
  with check ((select auth.uid()) = user_id);

drop policy if exists "Users can update their own crickboard data" on public.crickboard_data;
create policy "Users can update their own crickboard data"
  on public.crickboard_data for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

grant select, insert, update on public.crickboard_data to authenticated;

create table if not exists public.scorecard_shares (
  share_token uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  match_id text not null,
  match_data jsonb not null,
  updated_at timestamptz not null default now(),
  unique (user_id, match_id)
);

alter table public.scorecard_shares enable row level security;

drop policy if exists "Users can read their own scorecard shares" on public.scorecard_shares;
create policy "Users can read their own scorecard shares"
  on public.scorecard_shares for select to authenticated
  using ((select auth.uid()) = user_id);

drop policy if exists "Users can create their own scorecard shares" on public.scorecard_shares;
create policy "Users can create their own scorecard shares"
  on public.scorecard_shares for insert to authenticated
  with check ((select auth.uid()) = user_id);

drop policy if exists "Users can update their own scorecard shares" on public.scorecard_shares;
create policy "Users can update their own scorecard shares"
  on public.scorecard_shares for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

drop policy if exists "Users can revoke their own scorecard shares" on public.scorecard_shares;
create policy "Users can revoke their own scorecard shares"
  on public.scorecard_shares for delete to authenticated
  using ((select auth.uid()) = user_id);

grant select, insert, update, delete on public.scorecard_shares to authenticated;

create or replace function public.get_public_scorecard(p_share_token uuid)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select jsonb_build_object(
    'match_data', s.match_data,
    'updated_at', s.updated_at
  )
  from public.scorecard_shares as s
  where s.share_token = p_share_token
  limit 1;
$$;

revoke all on function public.get_public_scorecard(uuid) from public;
grant execute on function public.get_public_scorecard(uuid) to anon, authenticated;
