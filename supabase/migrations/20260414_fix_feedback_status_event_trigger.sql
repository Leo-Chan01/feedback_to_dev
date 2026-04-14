create or replace function public.log_feedback_status_change()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if tg_op = 'INSERT' then
    insert into public.feedback_status_events (
      feedback_id,
      changed_by,
      old_status,
      new_status
    )
    values (new.id, new.created_by, null, new.status);

    return new;
  end if;

  if old.status is distinct from new.status then
    new.resolved_at = case when new.status = 'resolved' then now() else null end;

    insert into public.feedback_status_events (
      feedback_id,
      changed_by,
      old_status,
      new_status
    )
    values (new.id, auth.uid(), old.status, new.status);
  end if;

  return new;
end;
$$;

drop trigger if exists log_feedback_status_change on public.feedback_items;
drop trigger if exists log_feedback_status_change_insert on public.feedback_items;
drop trigger if exists log_feedback_status_change_update on public.feedback_items;

create trigger log_feedback_status_change_insert
after insert on public.feedback_items
for each row execute function public.log_feedback_status_change();

create trigger log_feedback_status_change_update
before update on public.feedback_items
for each row execute function public.log_feedback_status_change();