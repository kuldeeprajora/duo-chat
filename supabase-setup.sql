-- UsTalks (Duo Chat): offline mailbox + server clock + phone alerts.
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

-- ===== Phone alerts (ntfy) sent from the server =====
-- ntfy.sh now blocks publishes that come from a browser (any request with Origin / Sec-Fetch headers → 403).
-- So the app asks Supabase to send the ping. Only "duochat-…" topics, at most one ping per topic every 5 s,
-- and the app only ever sends a generic text (never the chat message).
create extension if not exists pg_net with schema extensions;

create table if not exists public.duochat_ping_log (
  topic text primary key,
  at    timestamptz not null default now()
);
alter table public.duochat_ping_log enable row level security;
revoke all on public.duochat_ping_log from anon, authenticated;

create or replace function public.duochat_ping(p_topic text, p_title text, p_message text, p_click text) returns text
language plpgsql security definer set search_path = public, extensions as $$
declare
  last_at timestamptz;
  body jsonb;
begin
  if p_topic is null or p_topic !~ '^duochat-[A-Za-z0-9_-]{4,64}$' then return 'bad-topic'; end if;
  select at into last_at from duochat_ping_log where topic = p_topic;
  if last_at is not null and now() - last_at < interval '5 seconds' then return 'throttled'; end if;
  insert into duochat_ping_log (topic, at) values (p_topic, now())
    on conflict (topic) do update set at = now();
  delete from duochat_ping_log where at < now() - interval '30 days';
  body := jsonb_build_object('topic', p_topic,
                             'title', left(coalesce(nullif(p_title, ''), 'UsTalks'), 60),
                             'message', left(coalesce(nullif(p_message, ''), 'New message arrived'), 120),
                             'tags', jsonb_build_array('speech_balloon'),
                             'priority', 4);
  if p_click ~ '^(duochat://open|https://[^[:space:]]{1,250})$' then body := body || jsonb_build_object('click', p_click); end if;
  perform net.http_post(url := 'https://ntfy.sh/', body := body, headers := '{"Content-Type":"application/json"}'::jsonb);
  return 'ok';
end $$;

revoke all on function public.duochat_ping(text, text, text, text) from public;
grant execute on function public.duochat_ping(text, text, text, text) to anon, authenticated;
