\set ON_ERROR_STOP on
begin;
insert into auth.users(id) values ('00000000-0000-0000-0000-000000000001'),('00000000-0000-0000-0000-000000000002');
set local role authenticated;
select set_config('request.jwt.claim.sub','00000000-0000-0000-0000-000000000001',true);
do $$
declare s jsonb:='{"format":"khutwa-progress","version":2,"data":{"level":"A1"}}';
begin
 if public.save_learning_backup(0,s)<>1 then raise exception 'first revision'; end if;
 if public.save_learning_backup(1,s)<>2 then raise exception 'second revision'; end if;
 begin perform public.save_learning_backup(1,s); raise exception 'stale accepted'; exception when serialization_failure then null; end;
 begin perform public.save_learning_backup(2,'{}'::jsonb); raise exception 'invalid accepted'; exception when invalid_parameter_value then null; end;
 begin perform public.save_learning_backup(2,null); raise exception 'null accepted'; exception when invalid_parameter_value then null; end;
 begin update public.learning_backups set revision=99; raise exception 'direct mutation accepted'; exception when insufficient_privilege then null; end;
 begin perform public.delete_learning_backup(1); raise exception 'stale delete accepted'; exception when serialization_failure then null; end;
 if (select revision from public.learning_backups)<>2 then raise exception 'wrong revision'; end if;
end $$;
select set_config('request.jwt.claim.sub','00000000-0000-0000-0000-000000000002',true);
do $$
begin
 if exists(select 1 from public.learning_backups) then raise exception 'cross account read'; end if;
 begin perform public.delete_learning_backup(2); raise exception 'cross account delete'; exception when serialization_failure then null; end;
 if public.save_learning_backup(0,'{"format":"khutwa-progress","version":2,"data":{"level":"B1"}}')<>1 then raise exception 'second user create'; end if;
 if (select snapshot->'data'->>'level' from public.learning_backups)<>'B1' then raise exception 'wrong account'; end if;
 perform public.delete_learning_backup(1);
 if exists(select 1 from public.learning_backups) then raise exception 'own delete failed'; end if;
 if has_function_privilege('authenticated','public.request_learner(text)','execute') then raise exception 'social access enabled'; end if;
 if has_function_privilege('authenticated','public.send_partner_message(bigint,text)','execute') then raise exception 'chat access enabled'; end if;
 if has_table_privilege('authenticated','public.learner_profiles','insert') then raise exception 'profile access enabled'; end if;
end $$;
select set_config('request.jwt.claim.sub','00000000-0000-0000-0000-000000000001',true);
do $$ begin if (select revision from public.learning_backups)<>2 then raise exception 'first account altered'; end if; end $$;
set local role anon;
select set_config('request.jwt.claim.sub','',true);
do $$
begin
 if has_function_privilege('anon','public.save_learning_backup(bigint,jsonb)','execute') then raise exception 'anonymous save'; end if;
 if has_table_privilege('anon','public.learning_backups','select') then raise exception 'anonymous read'; end if;
end $$;
rollback;
select 'ACCOUNT SECURITY CHECKS PASSED' as result;
