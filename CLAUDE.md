# Pulso — instrucciones para Claude

Pulso es un simulador de casos clínicos de código abierto para estudiantes de medicina en México (pregrado, internado, preparación ENARM). Todo el texto de la app, los casos y los mensajes de commit van **en español de México**.

## Arquitectura

- `index.html`: toda la app (HTML, CSS y JS en un solo archivo, sin build ni dependencias). Los 4 casos incluidos están en `<script type="application/json" id="builtin">`.
- `cases/*.json` + `cases/index.json`: biblioteca pública que la app carga en GitHub Pages. `index.json` lista los archivos.
- `cases/img/`: imágenes de casos publicados por issue. La sala del paciente es una ilustración SVG dentro de `index.html`; no hay fotos de sala.
- `.github/workflows/casos.yml` + `.github/scripts/caso.mjs`: reciben casos enviados como issues `[Caso] …`, los validan y los publican al poner la etiqueta `aprobado`.
- `.github/workflows/claude.yml`: responde a `@claude` en issues y PR (solo dueño o colaboradores).
- `manifest.webmanifest`, `sw.js`, `icons/`: app instalable. **Si cambias `index.html`, sube la versión de `CACHE` en `sw.js`** (`pulso-v1` → `pulso-v2`…).
- «Cuaderno» en `index.html`: plantilla local de razonamiento clínico; guarda en `localStorage` bajo `pulso.reasoning-notes.v1`, permite exportar `.txt` y no transmite notas. No añadir sincronización ni enviar contenido a servicios externos sin decisión explícita del propietario.
- Se publica con GitHub Pages desde `main`, carpeta raíz: https://ernetochale.github.io/Pulso/
- Estadísticas anónimas con GoatCounter (`ernestochale.goatcounter.com`); nunca envíes datos personales.

## Formato de caso (v1)

Documentado en `README.md` → «Formato del caso». Lo esencial: `states` con signos (`v`), `worse {after, to}`, `goal`, `end`; `history`, `exam`, `tests` (resultado por estado con `"*"`), `treatments` (`goto/when`, `effects [{when, ifDone, goto, note}]`, `harm`, `delay`, `needs`); `scoring.critical` con `by`/`before`; `scoring.avoid`; `diagnosis`; `disposition`; `quiz` (preguntas tipo ENARM `{q, options, correct, why}`); `debrief {summary, points, refs}`.

Los resultados de laboratorio con formato `Analito valor unidad · …` se muestran en tabla con referencias (ver `REF` en `index.html`).

## Reglas clínicas (obligatorias)

- Basa cada caso en guías vigentes y cítalas en `debrief.refs` (autor, título, revista, año). No inventes referencias.
- Verifica dosis por kg y máximos, sobre todo en pediatría. Si dudas de un dato, no lo pongas.
- Cada caso debe tener: estados que empeoren con el tiempo, al menos un error con `harm` que enseñe algo, acciones críticas con tiempos, diagnóstico con distractores plausibles, destino y 3 preguntas tipo ENARM.
- Nada de datos reales de pacientes. Imágenes solo propias, generadas o con licencia libre.
- El Cuaderno es una herramienta educativa local. Mantén el aviso de privacidad y evita almacenar identificadores o datos clínicos reales; no conectes sus notas con GoatCounter ni con el estudio de aprendizaje.

## Cómo trabajar

1. Nunca hagas push directo a `main` en tareas automáticas: crea una rama `claude/<tema>` y abre un pull request en español explicando qué cambió y por qué.
2. Valida la sintaxis del JS: extrae el último `<script>` de `index.html` y corre `node --check`.
3. Valida cada JSON de `cases/` (que `start`, los `worse.to`, `goto` y los `when` existan en `states`).
4. Prueba en navegador (Playwright) al menos: abrir la biblioteca, jugar un caso hasta el objetivo y hasta la muerte, cerrar con diagnóstico, destino y preguntas; revisar que no haya errores en consola. Prueba también a 390 px de ancho.
5. Mantén el diseño: papel de ECG, Fraunces en títulos y Arial en texto, botones redondos, tarjetas cuadradas. No agregues dependencias externas.
6. Actualiza `README.md` cuando cambie el formato o una función visible.
