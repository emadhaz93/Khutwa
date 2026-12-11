-- Khutwa optional cloud backup: each authenticated learner owns one snapshot.
begin;
create table public.learning_backups (
 user_id uuid primary key references auth.users(id) on delete cascade,
 revision bigint not null default 1 check (revision > 0),
 updated_at timestamptz not null default now(),
 snapshot jsonb not null check (
  jsonb_typeof(snapshot) = 'object'
  and snapshot->>'format' = 'khutwa-progress'
  and snapshot->>'version' = '2'
  and jsonb_typeof(snapshot->'data') = 'object'
  and octet_length(snapshot::text) <= 2000000
 )
);
alter table public.learning_backups enable row level security;
revoke all on public.learning_backups from public, anon, authenticated;
grant select, insert, update, delete on public.learning_backups to authenticated;
create policy backup_read on public.learning_backups for select to authenticated using ((select auth.uid()) = user_id);
create policy backup_insert on public.learning_backups for insert to authenticated with check ((select auth.uid()) = user_id);
create policy backup_update on public.learning_backups for update to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create policy backup_delete on public.learning_backups for delete to authenticated using ((select auth.uid()) = user_id);
-- Compare-and-swap prevents silent overwrites by a second phone.
create function public.save_learning_backup(expected_revision bigint, new_snapshot jsonb)
returns bigint language plpgsql security invoker set search_path = '' as $$
declare new_revision bigint;
begin
 if auth.uid() is null then raise exception 'authentication required'; end if;
 if expected_revision = 0 then
  insert into public.learning_backups(user_id, snapshot)
  values (auth.uid(), new_snapshot)
  on conflict (user_id) do nothing returning revision into new_revision;
 else
  update public.learning_backups
  set snapshot = new_snapshot, revision = revision + 1, updated_at = now()
  where user_id = auth.uid() and revision = expected_revision
  returning revision into new_revision;
 end if;
 if new_revision is null then raise exception 'backup_revision_conflict' using errcode='40001'; end if;
 return new_revision;
end;
$$;
revoke all on function public.save_learning_backup(bigint,jsonb) from public, anon;
grant execute on function public.save_learning_backup(bigint,jsonb) to authenticated;
commit;
