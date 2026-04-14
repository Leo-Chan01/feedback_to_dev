create table if not exists public.users (
  id uuid primary key references auth.users (id) on delete cascade,
  access_id text not null unique,
  email text not null unique,
  name text not null,
  role text not null default 'client' check (role in ('admin', 'client')),
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.client_projects (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  description text,
  status text not null default 'active' check (status in ('active', 'archived')),
  created_by uuid references public.users (id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.project_members (
  project_id uuid not null references public.client_projects (id) on delete cascade,
  user_id uuid not null references public.users (id) on delete cascade,
  role text not null default 'client' check (role in ('manager', 'client', 'viewer')),
  created_at timestamptz not null default now(),
  primary key (project_id, user_id)
);

create table if not exists public.feedback_items (
  id uuid primary key default gen_random_uuid(),
  project_id uuid not null references public.client_projects (id) on delete cascade,
  created_by uuid not null references public.users (id) on delete cascade,
  assigned_to uuid references public.users (id) on delete set null,
  title text not null,
  description text not null,
  type text not null default 'text' check (type in ('text', 'gallery', 'video', 'voice')),
  priority text not null default 'medium' check (priority in ('low', 'medium', 'high')),
  status text not null default 'pending' check (status in ('pending', 'in_progress', 'resolved')),
  resolved_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.feedback_status_events (
  id uuid primary key default gen_random_uuid(),
  feedback_id uuid not null references public.feedback_items (id) on delete cascade,
  changed_by uuid references public.users (id) on delete set null,
  old_status text,
  new_status text not null,
  created_at timestamptz not null default now()
);

create index if not exists idx_project_members_user_id
  on public.project_members (user_id);

create index if not exists idx_feedback_items_project_id
  on public.feedback_items (project_id);

create index if not exists idx_feedback_items_created_by
  on public.feedback_items (created_by);

create index if not exists idx_feedback_items_status
  on public.feedback_items (status);

create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create or replace function public.current_app_role()
returns text
language sql
stable
security definer
set search_path = public
as $$
  select role
  from public.users
  where id = auth.uid();
$$;

create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select coalesce(public.current_app_role() = 'admin', false);
$$;

create or replace function public.can_access_project(project_uuid uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select public.is_admin()
    or exists (
      select 1
      from public.project_members
      where project_id = project_uuid
        and user_id = auth.uid()
    );
$$;

create or replace function public.log_feedback_status_change()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if tg_op = 'INSERT' then
    insert into public.feedback_status_events (feedback_id, changed_by, old_status, new_status)
    values (new.id, new.created_by, null, new.status);
    return new;
  end if;

  if old.status is distinct from new.status then
    new.resolved_at = case when new.status = 'resolved' then now() else null end;

    insert into public.feedback_status_events (feedback_id, changed_by, old_status, new_status)
    values (new.id, auth.uid(), old.status, new.status);
  end if;

  return new;
end;
$$;

drop trigger if exists set_users_updated_at on public.users;
create trigger set_users_updated_at
before update on public.users
for each row execute function public.set_updated_at();

drop trigger if exists set_client_projects_updated_at on public.client_projects;
create trigger set_client_projects_updated_at
before update on public.client_projects
for each row execute function public.set_updated_at();

drop trigger if exists set_feedback_items_updated_at on public.feedback_items;
create trigger set_feedback_items_updated_at
before update on public.feedback_items
for each row execute function public.set_updated_at();

drop trigger if exists log_feedback_status_change on public.feedback_items;
create trigger log_feedback_status_change
before insert or update on public.feedback_items
for each row execute function public.log_feedback_status_change();

alter table public.users enable row level security;
alter table public.client_projects enable row level security;
alter table public.project_members enable row level security;
alter table public.feedback_items enable row level security;
alter table public.feedback_status_events enable row level security;

drop policy if exists users_select_authenticated on public.users;
create policy users_select_authenticated
on public.users
for select
to authenticated
using (true);

drop policy if exists users_manage_admin on public.users;
create policy users_manage_admin
on public.users
for all
to authenticated
using (public.is_admin())
with check (public.is_admin());

drop policy if exists projects_select_member_or_admin on public.client_projects;
create policy projects_select_member_or_admin
on public.client_projects
for select
to authenticated
using (public.can_access_project(id));

drop policy if exists projects_insert_admin on public.client_projects;
create policy projects_insert_admin
on public.client_projects
for insert
to authenticated
with check (public.is_admin());

drop policy if exists projects_update_admin on public.client_projects;
create policy projects_update_admin
on public.client_projects
for update
to authenticated
using (public.is_admin())
with check (public.is_admin());

drop policy if exists project_members_select_member_or_admin on public.project_members;
create policy project_members_select_member_or_admin
on public.project_members
for select
to authenticated
using (public.can_access_project(project_id));

drop policy if exists project_members_manage_admin on public.project_members;
create policy project_members_manage_admin
on public.project_members
for all
to authenticated
using (public.is_admin())
with check (public.is_admin());

drop policy if exists feedback_items_select_accessible on public.feedback_items;
create policy feedback_items_select_accessible
on public.feedback_items
for select
to authenticated
using (
  public.is_admin()
  or created_by = auth.uid()
  or public.can_access_project(project_id)
);

drop policy if exists feedback_items_insert_accessible on public.feedback_items;
create policy feedback_items_insert_accessible
on public.feedback_items
for insert
to authenticated
with check (
  public.is_admin()
  or created_by = auth.uid()
  or public.can_access_project(project_id)
);

drop policy if exists feedback_items_update_admin on public.feedback_items;
create policy feedback_items_update_admin
on public.feedback_items
for update
to authenticated
using (public.is_admin())
with check (public.is_admin());

drop policy if exists feedback_status_events_select_accessible on public.feedback_status_events;
create policy feedback_status_events_select_accessible
on public.feedback_status_events
for select
to authenticated
using (
  exists (
    select 1
    from public.feedback_items
    where id = feedback_id
      and (
        public.is_admin()
        or created_by = auth.uid()
        or public.can_access_project(project_id)
      )
  )
);