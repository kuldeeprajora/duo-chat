-- Duo Chat: offline mailbox + server clock.
-- Run once in Supabase → SQL Editor. Safe to run again.
-- The mailbox holds only AES-GCM ciphertext (key derived from the Room ID, never sent to the server).
-- Items are deleted as soon as they are delivered; anything older than 30 days is purged.
-- The table is not reachable directly: clients can only use the functions below,
-- and must know the 128-bit mailbox id (derived from the Room ID) to read or delete anything.

create table if not exists public.duochat_mailbox (
  id         text primary key,          -- <box>:<item id>
  box        text not null,
  to_role    text not null,             -- 'admin' | 'member'
  payload    text not null,             -- base64(iv || AES-GCM ciphertext)
  created_at timestamptz not null default now()
);
create index if not exists duochat_mailbox_box on public.duochat_mailbox (box, to_role, created_at);
alter table public.duochat_mailbox enable row level security;
revoke all on public.duochat_mailbox from anon, authenticated;

create or replace function public.duochat_now() returns bigint
language sql stable as $$ select (extract(epoch from clock_timestamp()) * 1000)::bigint $$;

create or replace function public.duochat_box_put(p_id text, p_box text, p_to text, p_payload text) returns void
language sql security definer set search_path = public as $$
  delete from duochat_mailbox where created_at < now() - interval '30 days';
  insert into duochat_mailbox (id, box, to_role, payload)
  select p_box || ':' || p_id, p_box, p_to, p_payload
  where length(p_box) = 32 and length(p_id) between 1 and 80
    and p_to in ('admin', 'member') and length(p_payload) < 1500000
  on conflict (id) do update set payload = excluded.payload, created_at = now();
$$;

create or replace function public.duochat_box_get(p_box text, p_to text)
returns table (id text, payload text)
language sql security definer set search_path = public as $$
  select split_part(m.id, ':', 2), m.payload from duochat_mailbox m
  where m.box = p_box and m.to_role = p_to and length(p_box) = 32
  order by m.created_at limit 200;
$$;

create or replace function public.duochat_box_del(p_box text, p_ids text[]) returns void
language sql security definer set search_path = public as $$
  delete from duochat_mailbox where box = p_box and id = any (select p_box || ':' || x from unnest(p_ids) x);
$$;

revoke all on function public.duochat_box_put(text, text, text, text) from public;
revoke all on function public.duochat_box_get(text, text) from public;
revoke all on function public.duochat_box_del(text, text[]) from public;
grant execute on function public.duochat_now() to anon, authenticated;
grant execute on function public.duochat_box_put(text, text, text, text) to anon, authenticated;
grant execute on function public.duochat_box_get(text, text) to anon, authenticated;
grant execute on function public.duochat_box_del(text, text[]) to anon, authenticated;
