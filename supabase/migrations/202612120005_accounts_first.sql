-- Accounts-first release gate. Community remains disabled until reviewed.
begin;
-- Disallow client-side mutation of revision or ownership. All writes use CAS.
revoke insert,update,delete on public.learning_backups from authenticated,anon,public;
alter table public.learning_backups add constraint backup_strict_shape check (
 (jsonb_typeof(snapshot)='object'
 and snapshot->>'format'='khutwa-progress'
 and snapshot->>'version'='2'
 and jsonb_typeof(snapshot->'data')='object'
 and octet_length(snapshot::text)<=2000000) is true
);
create or replace function public.save_learning_backup(expected_revision bigint,new_snapshot jsonb)
returns bigint language plpgsql security definer set search_path='' as $$
declare me uuid:=auth.uid(); new_revision bigint;
begin
 if me is null then raise exception 'authentication required' using errcode='42501'; end if;
 if expected_revision is null or expected_revision<0 or new_snapshot is null
 or (jsonb_typeof(new_snapshot)='object'
 and new_snapshot->>'format'='khutwa-progress'
 and new_snapshot->>'version'='2'
 and jsonb_typeof(new_snapshot->'data')='object'
 and octet_length(new_snapshot::text)<=2000000) is not true then
  raise exception 'invalid snapshot' using errcode='22023';
 end if;
 if expected_revision=0 then
  insert into public.learning_backups(user_id,snapshot)
  values(me,new_snapshot) on conflict(user_id) do nothing returning revision into new_revision;
 else
  update public.learning_backups set snapshot=new_snapshot,revision=revision+1,updated_at=now()
  where user_id=me and revision=expected_revision returning revision into new_revision;
 end if;
 if new_revision is null then raise exception 'backup_revision_conflict' using errcode='40001'; end if;
 return new_revision;
end; $$;
revoke all on function public.save_learning_backup(bigint,jsonb) from public,anon;
grant execute on function public.save_learning_backup(bigint,jsonb) to authenticated;
-- Delete cloud backup only with the revision the learner confirmed.
create function public.delete_learning_backup(expected_revision bigint)
returns void language plpgsql security definer set search_path='' as $$
declare me uuid:=auth.uid(); deleted_revision bigint;
begin
 if me is null then raise exception 'authentication required' using errcode='42501'; end if;
 delete from public.learning_backups where user_id=me and revision=expected_revision returning revision into deleted_revision;
 if deleted_revision is null then raise exception 'backup_revision_conflict' using errcode='40001'; end if;
end; $$;
revoke all on function public.delete_learning_backup(bigint) from public,anon;
grant execute on function public.delete_learning_backup(bigint) to authenticated;
-- Client feature flags alone do not protect the API. Until the pilot has
-- consent, age eligibility, moderation staffing and live security tests,
-- no authenticated client may use the social endpoints, even directly.
revoke all on public.learner_profiles,public.learner_blocks,public.learner_requests,public.learner_reports,public.chat_pilot_members,public.partner_messages,public.partner_message_reports from public,anon,authenticated;
revoke execute on function public.request_learner(text),public.my_learner_requests(),public.answer_learner_request(bigint,boolean),public.my_compatible_partners(),public.block_learner_request(bigint),public.report_learner_request(bigint,text),public.can_use_partner_chat(bigint),public.read_partner_messages(bigint,bigint),public.send_partner_message(bigint,text),public.report_partner_message(bigint,bigint,text) from public,anon,authenticated;
commit;
