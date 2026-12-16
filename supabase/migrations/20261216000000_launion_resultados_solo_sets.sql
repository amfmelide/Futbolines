-- =====================================================================
-- Liga La Unión · 16 dic 2026 (YA APLICADA en el proyecto AMF)
-- Los resultados se anotan solo en sets. Se guarda copia privada y se
-- convierten los resultados con partidas ([[4,1],[1,4],[4,2]]) a [[2,1]].
-- =====================================================================
create table if not exists public.liga_copias (
  id bigserial primary key,
  codigo text not null,
  datos jsonb not null,
  motivo text,
  creado timestamptz not null default now()
);
alter table public.liga_copias enable row level security;
revoke all on public.liga_copias from anon, authenticated;

insert into public.liga_copias (codigo, datos, motivo)
select codigo, datos, 'Antes de pasar los resultados a solo sets (16 dic 2026)'
from public.liga_publica where codigo = 'liga-launion-2026';

create or replace function pg_temp.a_corto(s jsonb) returns jsonb language sql immutable as $$
  select case when jsonb_typeof(s) = 'array' and jsonb_array_length(s) >= 2 then
    jsonb_build_array(jsonb_build_array(
      (select count(*) from jsonb_array_elements(s) x where (x->>0)::int > (x->>1)::int),
      (select count(*) from jsonb_array_elements(s) x where (x->>0)::int < (x->>1)::int)))
  else s end
$$;

update public.liga_publica p
set datos = jsonb_set(p.datos, '{calendario}', (
      select coalesce(jsonb_object_agg(g.key, (
        select coalesce(jsonb_agg((
          select coalesce(jsonb_agg(
            case when jsonb_typeof(m->'s') = 'array' then jsonb_set(m, '{s}', pg_temp.a_corto(m->'s')) else m end
            order by mi), '[]'::jsonb)
          from jsonb_array_elements(j) with ordinality as mm(m, mi)
        ) order by ji), '[]'::jsonb)
        from jsonb_array_elements(g.value) with ordinality as jj(j, ji)
      )), '{}'::jsonb)
      from jsonb_each(p.datos->'calendario') g
    )),
    updated_at = now()
where p.codigo = 'liga-launion-2026';
