-- Migración: alta automática de perfil al crear un usuario en Auth
-- Problema: crear un usuario en Supabase (Auth → Add user) solo lo inserta en
-- auth.users. La web lista desde public.perfiles, por lo que un usuario sin fila
-- en perfiles es invisible (incluido el panel de Admin, que solo edita perfiles
-- existentes). Este trigger crea el perfil automáticamente tras cada alta.
--
-- Rol por defecto: 'comercial', sin mánager, activo. El rol/equipo/objetivos
-- se ajustan después desde el panel de Admin.

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.perfiles (id, nombre, rol, activo)
  values (
    new.id,
    coalesce(
      nullif(new.raw_user_meta_data->>'full_name', ''),
      nullif(new.raw_user_meta_data->>'name', ''),
      split_part(new.email, '@', 1)
    ),
    'comercial',
    true
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();
