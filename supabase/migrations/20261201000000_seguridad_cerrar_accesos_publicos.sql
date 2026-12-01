-- =====================================================================
-- Seguridad · 1 dic 2026 (YA APLICADA en el proyecto AMF)
-- =====================================================================
-- 1) Calendario: las funciones con contraseña solo las ejecuta el servidor (amf-web, con freno)
revoke execute on function public.calendario_check(text) from public, anon, authenticated;
revoke execute on function public.calendario_guardar(text, uuid, text, text, text, date, date, text) from public, anon, authenticated;
revoke execute on function public.calendario_borrar(text, uuid) from public, anon, authenticated;
grant execute on function public.calendario_check(text) to service_role;
grant execute on function public.calendario_guardar(text, uuid, text, text, text, date, date, text) to service_role;
grant execute on function public.calendario_borrar(text, uuid) to service_role;

-- 2) Pedidos de camisetas (pedidos cerrados): nadie puede escribir ni leer con la clave pública.
drop policy if exists "Permitir insertar pedidos" on public.pedidos_camisetas;
revoke all on public.pedidos_camisetas from anon, authenticated;

-- 3) amf-avisos (ya no se usa; tablas vacías): parejas y push_subscriptions dejan de ser públicas
do $$
declare t text; pol record;
begin
  foreach t in array array['parejas', 'push_subscriptions'] loop
    if to_regclass('public.' || t) is not null then
      execute format('alter table public.%I enable row level security', t);
      for pol in select policyname from pg_policies where schemaname = 'public' and tablename = t loop
        execute format('drop policy %I on public.%I', pol.policyname, t);
      end loop;
      execute format('revoke all on public.%I from anon, authenticated', t);
    end if;
  end loop;
end $$;

-- 4) search_path fijo en la función del disparador
alter function public.borrar_subscripciones_pareja() set search_path = public;
