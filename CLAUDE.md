# Web de la Asociación Melide Futbolín (amfmelide.es)

## Marcas por página
- **Liga La Unión (`k7m2x9/`) no lleva NADA de la AMF**: ni logo, ni nombre, ni enlaces a `legal.html`, ni pie común de la AMF, ni analítica (Cloudflare Web Analytics va solo en las páginas de la AMF). Usa su propio escudo (dorado, muñeco de futbolín), su propio aviso legal y su propia imagen para compartir (`k7m2x9/og.jpg`).
- La marca AMF y el logo "M." son solo para las páginas de la AMF y la **Liga Melide** (`liga.html`).
- Al tocar varias páginas a la vez (pies legales, favicons, analítica, imágenes para compartir), excluir `k7m2x9/`.

## Otras reglas
- **Notion es la memoria compartida entre sesiones**: siempre, antes de empezar y otra vez antes de publicar (PR/merge), revisar Notion (Centro de proyectos, «Registro de versiones», «Pendientes») y `git log origin/main` para ver qué han hecho otras sesiones y no pisarlo. Al terminar, apuntar los cambios en Notion.
- Ciegos (torneos pequeños a sorteo) es una herramienta aparte en `r5c2w8/` para poder prestarla: sin enlaces al panel de torneos (`zt4k9m/`), ni a la web pública, ni a la AMF Admin. Se entra desde el Admin de la portada (botón «🎲 Ciegos», con la misma contraseña) y se presta con **enlaces de invitado que caducan solos** (`?inv=…`, firmados por `torneo-api`): el invitado sólo ve y toca los torneos que crea él.
- Ciegos: al cambiar cualquier archivo que usa (`zt4k9m/ciegos*.js`, `store.js`, `comun.js`, `app.css`…) hay que subir la versión `?v=` en `r5c2w8/index.html`, `r5c2w8/tv.html` y `const V` de `r5c2w8/sw.js` (lo vigila `zt4k9m/tests/version.test.js`). Antes de publicar: `node --test zt4k9m/tests/*.test.js` (incluye la prueba de estrés `fuzz.test.js`; `FUZZ_N=2000` para una más larga).
- El repositorio del ranking (`ranking-evo-amf`) no se toca: lo lleva un compañero.
- Liga Melide: las jornadas no tienen fecha exacta de juego (se juega fuera de orden), así que no se ofrece "Añadir al calendario" por jornada. El calendario abre en la primera jornada con partidos pendientes.
- Ideas de repositorios de referencia: ver `.claude/skills/ref-*`.
- Seguridad (1 dic 2026): las funciones SQL `calendario_check/guardar/borrar` solo las puede ejecutar `service_role`; `amf-web` las llama con la clave de servicio y con freno (`accion:"rpc"`). Al redesplegar `amf-web`, partir de la versión desplegada o de este repo, nunca de una copia antigua que las llame con la clave pública (dejaría el calendario sin poder editarse). `pedidos_camisetas`, `parejas` y `push_subscriptions` ya no se pueden leer ni escribir con la clave pública (migración `20261201000000_seguridad_cerrar_accesos_publicos.sql`).
- Liga La Unión (16 dic 2026): su contraseña ya no sale del secreto `MONTERROSO_PASS` sino de la huella SHA-256("launion:" + contraseña) en la tabla privada `web_claves` (fila `launion`), igual que O Piorno. Para cambiarla basta con actualizar esa huella. `supabase/functions/amf-web/index.ts` es copia exacta de lo desplegado (v19).
- Liga La Unión (16 dic 2026): los resultados se anotan **solo en sets** (2-0, 2-1, 1-2, 0-2, con botones), sin partidas. Formato `m.s = [[2,1]]` desde el punto de vista de la pareja local; los antiguos con partidas se convierten al cargar. El desempate es puntos → enfrentamiento directo → diferencia de sets. Copia previa en la tabla privada `liga_copias`. La Liga Melide sigue anotando partidas.
