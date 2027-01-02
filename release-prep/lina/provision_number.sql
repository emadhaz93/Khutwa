-- Operator-only closed pilot provisioning. No new public permissions.
begin;
grant insert (user_id,username,lina_id,discoverable,partner_opt_in,practice_level,practice_language)
on public.learner_profiles to service_role;
create or replace function public.provision_lina_number(p_user_id uuid,p_lina_id bigint,p_level text)
returns void
language plpgsql
security invoker
set search_path = ''
as $$
begin
  if p_user_id is null or p_lina_id is null or p_lina_id not between 100000000000 and 999999999999
    or p_level is null or p_level not in ('A1','A2','B1','B2','C1','C2') then
    raise exception 'invalid provisioning inputs' using errcode='22023';
  end if;
  insert into public.learner_profiles(user_id,username,lina_id,discoverable,partner_opt_in,practice_level,practice_language)
    overriding system value
    values(p_user_id,'lina_'||p_lina_id::text,p_lina_id,false,false,p_level,'de');
  insert into public.chat_pilot_members(user_id,enabled) values(p_user_id,true);
end;
$$;
revoke all on function public.provision_lina_number(uuid,bigint,text) from public,anon,authenticated;
grant execute on function public.provision_lina_number(uuid,bigint,text) to service_role;
commit;
