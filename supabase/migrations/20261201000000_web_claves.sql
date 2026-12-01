-- Huellas (SHA-256 con sal) de contraseñas de páginas sueltas, p. ej. la Liga O Piorno (p3z8n5).
-- Solo la lee la función amf-web con la clave de servicio: nadie más puede leerla.
-- Huella de la Liga O Piorno: SHA-256("piorno:" + contraseña) en la fila "piorno".
create table if not exists public.web_claves (
  nombre text primary key,
  huella text not null,
  updated_at timestamptz not null default now()
);
alter table public.web_claves enable row level security;
revoke all on public.web_claves from anon, authenticated;
