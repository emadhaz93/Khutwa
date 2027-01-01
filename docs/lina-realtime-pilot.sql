-- Staged, not deployed. Review against the live pilot schema before applying.
-- No message text, sender, conversation ID or room metadata in the signal.
begin;
create policy lina_private_user_signals on realtime.messages
for select to authenticated
using (
  extension = 'broadcast'
  and realtime.topic() = 'lina-user:' || (select auth.uid())::text
  and exists (select 1 from public.chat_pilot_members m where m.user_id = (select auth.uid()) and m.enabled)
);
create schema if not exists lina_private;
revoke all on schema lina_private from public, anon, authenticated;
create function lina_private.signal_partner_message() returns trigger
language plpgsql security definer set search_path = ''
as $$
declare recipient uuid;
begin
  select case when r.sender = new.sender then r.receiver else r.sender end into recipient
  from public.learner_requests r
  where r.id = new.request_id and r.state = 'accepted'
    and new.sender in (r.sender,r.receiver);
  if recipient is not null
     and exists (select 1 from public.chat_pilot_members m where m.user_id=recipient and m.enabled)
     and not exists (select 1 from public.learner_blocks b where
       (b.blocker=recipient and b.blocked=new.sender) or (b.blocker=new.sender and b.blocked=recipient)) then
    perform realtime.send('{}'::jsonb,'changed','lina-user:' || recipient::text,true);
  end if;
  return new;
exception when others then
  -- A missed hint must not roll back a durable message; polling repairs it.
  raise warning 'Lina private signal unavailable: %', SQLSTATE;
  return new;
end;
$$;
revoke all on function lina_private.signal_partner_message() from public, anon, authenticated;
create trigger lina_signal_partner_insert after insert on public.partner_messages
for each row execute function lina_private.signal_partner_message();
commit;
