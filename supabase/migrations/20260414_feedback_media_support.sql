alter table public.feedback_items
  add column if not exists media_bucket text,
  add column if not exists media_path text,
  add column if not exists media_file_name text,
  add column if not exists media_mime_type text,
  add column if not exists media_size bigint;

do $$
begin
  if not exists (
    select 1
    from storage.buckets
    where id = 'feedback-media'
  ) then
    insert into storage.buckets (
      id,
      name,
      public,
      file_size_limit,
      allowed_mime_types
    )
    values (
      'feedback-media',
      'feedback-media',
      false,
      52428800,
      array[
        'image/jpeg',
        'image/png',
        'image/webp',
        'video/mp4',
        'video/quicktime',
        'audio/mp4',
        'audio/mpeg',
        'audio/wav',
        'audio/x-m4a'
      ]
    );
  end if;
end $$;

drop policy if exists feedback_media_insert_authenticated on storage.objects;
create policy feedback_media_insert_authenticated
on storage.objects
for insert
to authenticated
with check (
  bucket_id = 'feedback-media'
  and (storage.foldername(name))[1] = 'feedback'
  and array_length(storage.foldername(name), 1) >= 2
);

drop policy if exists feedback_media_select_accessible on storage.objects;
create policy feedback_media_select_accessible
on storage.objects
for select
to authenticated
using (
  bucket_id = 'feedback-media'
  and exists (
    select 1
    from public.feedback_items feedback
    where feedback.id::text = (storage.foldername(name))[2]
      and (
        public.is_admin()
        or feedback.created_by = auth.uid()
        or public.can_access_project(feedback.project_id)
      )
  )
);

drop policy if exists feedback_media_delete_owner_or_admin on storage.objects;
create policy feedback_media_delete_owner_or_admin
on storage.objects
for delete
to authenticated
using (
  bucket_id = 'feedback-media'
  and (
    public.is_admin()
    or owner_id = auth.uid()::text
  )
);