-- Disposable PostgreSQL CI only. Three synthetic identities.
begin;
insert into auth.users(id) values ('00000000-0000-0000-0000-000000000101'),('00000000-0000-0000-0000-000000000102'),('00000000-0000-0000-0000-000000000103');
insert into public.chat_pilot_members(user_id,enabled) values ('00000000-0000-0000-0000-000000000101',true),('00000000-0000-0000-0000-000000000102',true);
set local role authenticated;
select set_config('request.jwt.claim.sub','00000000-0000-0000-0000-000000000103',true);
do $$ begin
 if exists(select user_id from public.chat_pilot_members) then raise exception 'membership leak'; end if;
 begin insert into public.learner_profiles(user_id,username) values(auth.uid(),'outsider'); raise exception 'unapproved profile'; exception when insufficient_privilege then null; end;
 if exists(select 1 from public.my_learner_requests()) then raise exception 'outsider requests'; end if;
end $$;
select set_config('request.jwt.claim.sub','00000000-0000-0000-0000-000000000101',true);
insert into public.learner_profiles(user_id,username,discoverable,practice_level,practice_language,partner_opt_in) values(auth.uid(),'pilot_one',true,'A1','de',true);
select set_config('request.jwt.claim.sub','00000000-0000-0000-0000-000000000102',true);
insert into public.learner_profiles(user_id,username,discoverable,practice_level,practice_language,partner_opt_in) values(auth.uid(),'pilot_two',true,'A1','de',true);
select public.request_learner('pilot_one');
select set_config('request.jwt.claim.sub','00000000-0000-0000-0000-000000000101',true);
do $$ declare thread bigint; begin
 select request_id into strict thread from public.my_learner_requests() where incoming;
 perform public.answer_learner_request(thread,true);
 if not public.can_use_partner_chat(thread) then raise exception 'approved chat denied'; end if;
 if not exists(select 1 from public.my_compatible_partners()) then raise exception 'matching failed'; end if;
 perform public.send_partner_message(thread,'Hallo!');
end $$;
select set_config('request.jwt.claim.sub','00000000-0000-0000-0000-000000000102',true);
do $$ declare thread bigint; begin
 select request_id into strict thread from public.my_learner_requests();
 if not exists(select 1 from public.read_partner_messages(thread) where body='Hallo!' and not mine) then raise exception 'message missing'; end if;
 perform public.block_learner_request(thread);
 if public.can_use_partner_chat(thread) then raise exception 'blocked chat still active'; end if;
end $$;
reset role;
update public.chat_pilot_members set enabled=false where user_id='00000000-0000-0000-0000-000000000101';
set local role authenticated;
select set_config('request.jwt.claim.sub','00000000-0000-0000-0000-000000000101',true);
do $$ begin
 if exists(select 1 from public.learner_profiles) then raise exception 'revoked profile access'; end if;
 if exists(select 1 from public.my_compatible_partners()) then raise exception 'revoked matching access'; end if;
 if has_table_privilege('authenticated','public.partner_messages','SELECT') then raise exception 'direct message access'; end if;
 if has_function_privilege('anon','public.send_partner_message(bigint,text)','EXECUTE') then raise exception 'anon chat'; end if;
end $$;
rollback;
select 'CLOSED PILOT SECURITY CHECKS PASSED' as result;
