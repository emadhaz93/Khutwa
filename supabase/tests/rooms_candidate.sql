-- CI only. Synthetic identities in transaction, rolled back.
begin;
insert into auth.users(id) values ('00000000-0000-0000-0000-000000000201'),('00000000-0000-0000-0000-000000000202'),('00000000-0000-0000-0000-000000000203');
insert into public.chat_pilot_members(user_id,enabled) values ('00000000-0000-0000-0000-000000000201',true),('00000000-0000-0000-0000-000000000202',true),('00000000-0000-0000-0000-000000000203',true);
insert into public.learner_profiles(user_id,username,practice_level,practice_language,partner_opt_in) values
 ('00000000-0000-0000-0000-000000000201','room_one','A1','de',true),
 ('00000000-0000-0000-0000-000000000202','room_two','A1','de',true),
 ('00000000-0000-0000-0000-000000000203','room_three','B1','de',true);
update public.learning_rooms set enabled=true where level='A1';
set local role authenticated;
select set_config('request.jwt.claim.sub','00000000-0000-0000-0000-000000000201',true);
do $$ declare rid bigint; begin
 select room_id into strict rid from public.my_learning_rooms();
 perform public.send_learning_room(rid,'Hallo!');
 if has_table_privilege('authenticated','public.learning_room_messages','SELECT') then raise exception 'direct room read'; end if;
end $$;
select set_config('request.jwt.claim.sub','00000000-0000-0000-0000-000000000202',true);
do $$ declare rid bigint; mid bigint; begin
 select room_id into strict rid from public.my_learning_rooms();
 select message_id into strict mid from public.read_learning_room(rid) where not mine;
 perform public.report_learning_room(rid,mid,'other');
 perform public.block_learning_room_sender(rid,mid);
 if exists(select 1 from public.read_learning_room(rid)) then raise exception 'blocked sender visible'; end if;
end $$;
select set_config('request.jwt.claim.sub','00000000-0000-0000-0000-000000000203',true);
do $$ begin
 if exists(select 1 from public.my_learning_rooms()) then raise exception 'wrong level room'; end if;
 begin perform public.read_learning_room(1); raise exception 'wrong level read accepted'; exception when raise_exception then if sqlerrm<>'unavailable' then raise; end if; end;
 if has_function_privilege('anon','public.send_learning_room(bigint,text)','EXECUTE') then raise exception 'anon send'; end if;
end $$;
rollback;
select 'ROOM CANDIDATE SECURITY CHECKS PASSED' as result;
