-- Closed pilot: per-recipient private invalidation; no message body or thread identifiers.
create schema if not exists lina_private;
revoke all on schema lina_private from public, anon, authenticated;
grant usage on schema lina_private to authenticated;
create function lina_private.signal_member() returns boolean
language sql stable security definer set search_path = ''
as $$
 select exists(select 1 from public.chat_pilot_members m where m.user_id=(select auth.uid()) and m.enabled)
$$;
revoke all on function lina_private.signal_member() from public, anon, authenticated;
grant execute on function lina_private.signal_member() to authenticated;
create policy lina_private_user_signals on realtime.messages
for select to authenticated using (
  extension = 'broadcast' and realtime.topic() = 'lina-user:' || (select auth.uid())::text
  and (select lina_private.signal_member())
);
create function lina_private.signal_partner_message() returns trigger
language plpgsql security definer set search_path = ''
as $$
declare recipient uuid;
begin
  -- The original RPC checks both participants, opt-in and block state.
  if not public.can_use_partner_chat(new.request_id) or new.sender is distinct from auth.uid() then return new; end if;
  select case when r.sender = new.sender then r.receiver else r.sender end into recipient
  from public.learner_requests r where r.id=new.request_id and r.state='accepted';
  if recipient is not null then
    perform realtime.send('{}'::jsonb,'changed','lina-user:' || recipient::text,true);
  end if;
  return new;
exception when others then
  raise warning 'Lina private signal unavailable: %', SQLSTATE;
  return new;
end;
$$;
revoke all on function lina_private.signal_partner_message() from public, anon, authenticated;
create trigger lina_signal_partner_insert after insert on public.partner_messages
for each row execute function lina_private.signal_partner_message();
create function lina_private.signal_room_message() returns trigger
language plpgsql security definer set search_path = ''
as $$
declare recipient uuid;
begin
  if not public.room_access(new.room_id) or new.sender is distinct from auth.uid() then return new; end if;
  for recipient in
    select p.user_id from public.learning_rooms r
    join public.learner_profiles p on p.partner_opt_in and p.practice_level=r.level and p.practice_language=r.language
    join public.chat_pilot_members m on m.user_id=p.user_id and m.enabled
    where r.id=new.room_id and r.enabled and p.user_id<>new.sender
      and not exists(select 1 from public.learner_blocks b where
        (b.blocker=p.user_id and b.blocked=new.sender) or (b.blocker=new.sender and b.blocked=p.user_id))
  loop
    perform realtime.send('{}'::jsonb,'changed','lina-user:' || recipient::text,true);
  end loop;
  return new;
exception when others then
  raise warning 'Lina room signal unavailable: %', SQLSTATE;
  return new;
end;
$$;
revoke all on function lina_private.signal_room_message() from public, anon, authenticated;
create trigger lina_signal_room_insert after insert on public.learning_room_messages
for each row execute function lina_private.signal_room_message();
