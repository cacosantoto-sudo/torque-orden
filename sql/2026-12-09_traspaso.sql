-- =====================================================================
-- Traspaso de Torque & Orden a otro dueño
-- Pegar en Supabase > SQL Editor y correr DE A UN PASO.
-- Antes, reemplazar:
--   CORREO_NUEVO_DUENO  -> el correo con el que el nuevo dueño entra a la app
--   CORREO_VIEJO_DUENO  -> el correo con el que entraba el dueño anterior
-- =====================================================================

-- ---------- PASO 1: mirar cómo está hoy (no cambia nada) ----------
select 'admin del sistema' as que, u.email as dato
  from public.admins_sistema a join auth.users u on u.id = a.usuario_id
union all
select 'taller: ' || t.nombre || ' (plan ' || t.plan || ')', u.email || ' = ' || m.rol
  from public.talleres t
  join public.miembros m on m.taller_id = t.id
  join auth.users u on u.id = m.usuario_id
 order by 1;

-- ---------- PASO 2: el nuevo dueño pasa a ser el administrador ----------
-- (el administrador es el único que puede subir de plan a un taller)
delete from public.admins_sistema;
insert into public.admins_sistema (usuario_id)
  select id from auth.users where lower(email) = lower('CORREO_NUEVO_DUENO');

-- ---------- PASO 3: sus talleres quedan en plan Oro (todo habilitado) ----------
update public.talleres set plan = 'oro'
 where id in (select m.taller_id from public.miembros m
                join auth.users u on u.id = m.usuario_id
               where lower(u.email) = lower('CORREO_NUEVO_DUENO') and m.rol = 'dueno');

-- ---------- PASO 4: sacar al dueño anterior de los talleres del nuevo dueño ----------
-- (si figuraba como empleado; no toca a nadie que sea "dueno")
delete from public.miembros
 where usuario_id in (select id from auth.users where lower(email) = lower('CORREO_VIEJO_DUENO'))
   and rol <> 'dueno'
   and taller_id in (select m.taller_id from public.miembros m
                       join auth.users u on u.id = m.usuario_id
                      where lower(u.email) = lower('CORREO_NUEVO_DUENO') and m.rol = 'dueno');

-- ---------- PASO 5: control (volver a correr el PASO 1) ----------
-- Tiene que salir el correo nuevo como "admin del sistema" y su taller en plan oro.
