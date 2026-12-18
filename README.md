# Pulso — simulador de casos clínicos

App web de código abierto para estudiar con pacientes virtuales: interrogas, exploras, pides estudios y das tratamiento mientras el paciente evoluciona con el tiempo y con tus decisiones. Al final te da retroalimentación: acciones críticas, errores con riesgo, diagnóstico y puntos clave con referencias.

Es un solo archivo (`index.html`), sin servidor ni base de datos.

### Qué incluye

- **Simulación con tiempo:** cada acción consume minutos; los laboratorios tardan en llegar y se ven como órdenes pendientes; modo opcional de reloj en tiempo real (1 min simulado cada 3 s).
- **Expediente clínico:** pulsera del paciente (las alergias se revelan al interrogarlas), buscador de órdenes, pestañas de Expediente, Resultados, Signos (hoja de signos vitales), Órdenes y Notas, y notas de enfermería automáticas cuando el paciente cambia.
- **Laboratorios en tabla:** los resultados con formato `Analito valor unidad · …` se muestran con valores de referencia y flechas ↑↓, sin cambiar el JSON.
- **Cierre del caso:** diagnóstico y destino del paciente (alta, piso, intermedios, UCI, quirófano/hemodinamia), ambos calificados.
- **Monitor vivo con sonido:** ECG, pletismografía, alarmas y pitido por latido.
- **Retroalimentación:** puntaje, acciones críticas con el minuto en que se hicieron, errores con riesgo, gráfica de signos vitales, línea de tiempo, puntos clave y referencias.
- **Biblioteca:** búsqueda y filtros por especialidad y dificultad.
- **Cuaderno de razonamiento:** plantilla de cinco pasos para formular el problema, priorizar diferenciales, elegir estudios y planear la reevaluación; guarda y exporta ejercicios localmente.
- **Cuentas locales:** historial, desempeño por especialidad, casos propios públicos o privados.
- **Casos incluidos:** cetoacidosis diabética (ADA 2024), IAMCEST (ESC 2023), choque séptico por neumonía (SSC 2021) y crisis asmática grave pediátrica (GINA 2024).

## Publicarla en GitHub Pages

1. Crea un repositorio nuevo (por ejemplo `pulso`) y sube todo el contenido de esta carpeta.
2. En el repositorio: **Settings → Pages → Build and deployment → Source: Deploy from a branch**, rama `main`, carpeta `/ (root)`.
3. En 1–2 minutos queda en `https://TU-USUARIO.github.io/pulso/`.

## Cuentas

Cada persona crea una cuenta con su nombre, su correo (opcional) y una contraseña de al menos 6 caracteres. La cuenta guarda:

- **Historial de puntajes:** cada caso resuelto con fecha, puntaje, si acertó el diagnóstico y los errores.
- **Casos propios:** los que agrega cada quien. Cada caso puede ser **público** o **privado**.

**Recuperar la contraseña.** Al crear la cuenta, la app muestra un **código de recuperación** (formato `XXXX-XXXX-XXXX`) que hay que guardar fuera de la app. Con «¿Olvidaste tu contraseña?» se escribe el nombre o correo y ese código, y se elige una contraseña nueva; en ese momento se genera un código nuevo y el anterior deja de servir. Desde «Mi perfil» → «Cuenta y seguridad» se puede cambiar el correo y la contraseña, o generar un código nuevo (pide la contraseña actual).

Las cuentas son **locales**: viven en el navegador y el dispositivo donde se crearon, sin servidor. Por eso la app no envía correos; el correo sirve para identificar la cuenta al recuperarla. La contraseña y el código se guardan como hash SHA-256, pero no es una medida de seguridad fuerte: no guardes datos de pacientes reales. Para pasar una cuenta a otro dispositivo, usa «Respaldar mi cuenta» y «Restaurar respaldo». Las cuentas creadas con PIN siguen funcionando; su PIN es su contraseña.

## Cuaderno de razonamiento

La sección «Cuaderno» ofrece una plantilla estructurada para practicar el razonamiento clínico en cinco pasos: representación del problema, problemas y datos clave, diagnóstico diferencial, estudios que cambian decisiones, y plan con reevaluación. Los ejercicios se guardan únicamente en el almacenamiento local del navegador (localStorage) y pueden exportarse como archivos de texto. No se sincronizan ni se envían a ningún servidor. No debe utilizarse para registrar información identificable de pacientes reales.

### Casos públicos

Un caso público se puede jugar de tres formas:

1. **Con un enlace:** en «Mi perfil» → «Enlace para compartir». El caso va comprimido dentro del enlace; quien lo abra lo juega sin cuenta y puede guardarlo en sus casos.
2. **Enviándolo a la biblioteca (para cualquier usuario):** en «Mi perfil» → «Enviar a la biblioteca». Se abre GitHub con un issue ya escrito; el usuario solo da clic en «Submit new issue» (necesita una cuenta gratis de GitHub). La automatización `.github/workflows/casos.yml`:
   - revisa el caso y responde en el issue si es válido o qué le falta;
   - cuando quien administra el repo agrega la etiqueta **`aprobado`**, lo guarda en `cases/`, actualiza `cases/index.json`, cierra el issue y el caso aparece para todos en 1–2 minutos;
   - los casos que envía el dueño del repositorio se publican sin esperar aprobación.
3. **Publicación directa (solo el dueño):** conectando un token en «Agregar caso» → «Conectar mi repositorio de GitHub».

## Agregar casos

Hay tres formas:

- **Desde la app:** entra a tu cuenta → «Agregar caso» → pega el JSON o sube el archivo, y elige si es público.
- **Desde la app, a GitHub (para todos tus dispositivos):** en «Agregar caso» abre «Conectar mi repositorio de GitHub», pon tu usuario, el repositorio y un token *fine-grained* con permiso **Contents: Read and write** solo para ese repo. Al agregar un caso con la casilla marcada, la app crea `cases/<id>.json` y actualiza `cases/index.json` con un commit. Pages lo publica en 1–2 minutos.
- **A mano:** sube el `.json` a la carpeta `cases/` y agrega su nombre a `cases/index.json`.

El token se guarda solo en el navegador donde lo escribes. No lo pongas en ningún archivo del repositorio.

## Página de inicio

- **Portada:** mensaje principal, monitor animado con etiquetas flotantes y cifras de la biblioteca (casos, especialidades, preguntas ENARM).
- **Tu progreso** está en «Mi perfil» (cuenta local o sincronizada): casos resueltos, promedio, mejor puntaje, diagnósticos correctos y días seguidos, más 8 insignias (primer paciente, constancia, diez guardias, ojo clínico, manos seguras, explorador, nadie se fue, excelencia) calculadas con el historial.
- **Caso del día:** cambia cada día y es el mismo para todos.
- **Cómo funciona** en 3 pasos y **Explora por especialidad**: cada especialidad tiene ícono y color propios (también en las tarjetas de la biblioteca) y al tocarla filtra la biblioteca.
- Las secciones aparecen con animaciones suaves que se desactivan si el sistema pide reducir movimiento. En el celular, la ventana «Apoya a Pulso» inicia minimizada.

## Sala del paciente

La pantalla del caso es una sala a pantalla completa:

- **Barra superior:** número y título del caso, paciente, reloj del caso y menú (reloj en tiempo real, sonido, salir a la biblioteca).
- **Al centro:** la sala ilustrada con el paciente en la cama, el monitor, el suero y la toma de oxígeno. El paciente respira al ritmo de su FR, cierra los ojos si está somnoliento o en paro, y se ve pálido, cianótico, febril o con dificultad respiratoria según su estado. El suero se llena cuando indicas líquidos. Tocar al paciente, el monitor, el acceso IV o el oxígeno abre su ventana.
- **Pestañas a la izquierda:** Paciente (interrogatorio base con botones genéricos —qué le pasó, enfermedades, medicamentos, alergias, tóxicos, familia y, en mujeres, regla/embarazo— que no revelan el caso; si el caso no tiene ese dato, el paciente responde «No que yo recuerde». Además, interrogatorio libre: el estudiante escribe su pregunta con sus palabras y el paciente responde con el dato del caso que más se parece; la búsqueda es local, por palabras clave y sinónimos clínicos, sin servicios externos. Cada pregunta consume tiempo, las que no se entienden cuestan 1 min y las repetidas se contestan de nuevo sin costo. Si se atora, «¿Te atoraste? Ver preguntas disponibles» muestra la lista), Exploración, Estabilizar (tratamiento) y Diferencial (razonamiento). Abren su ventana desde la izquierda.
- **Pestañas a la derecha:** Estudios, Resultados, Enfermería, Expediente y Entrega (diagnóstico y destino). Muestran avisos de pendientes y nuevos.
- **Encima de la escena:** el monitor con signos y alarmas, el médico adscrito (abre el expediente) y enfermería, el cuadro «Ahora» con el estado actual y el último evento, y abajo una barra con el expediente y los botones para reevaluar (+5, +15, +30 min, siguiente resultado).
- **En el celular** todo se apila: monitor, tiempo, sala, estado y las pestañas en dos columnas.

- **Monitor con alarmas:** cada signo se pinta en ámbar (fuera de rango) o rojo y parpadea (crítico), con flecha ▲▼ si cambió respecto al estado anterior. El monitor brilla en ámbar o rojo y destella cuando el paciente empeora (las alarmas sonoras siguen con el sonido activo).
- **Estudios en proceso:** bajo el monitor aparece cada estudio pedido con su cuenta regresiva y barra de avance; al llegar el resultado sale un aviso «Resultado listo» con botón «Ver».
- La ventana «Apoya a Pulso» se oculta mientras se juega un caso.

## Imágenes

Cada hallazgo de exploración, cada estudio y la presentación del paciente pueden llevar una imagen (radiografía, ECG, foto clínica, tomografía). Aparece en el expediente junto al resultado y se amplía con un toque.

- **Subirlas:** «Mi perfil» → «Imágenes» en el caso. La app las reduce a 1400 px y las guarda en el navegador.
- **Publicar con token (dueño):** las imágenes se suben como archivos a `cases/img/` y el caso las referencia.
- **Enviar a la biblioteca (cualquier usuario):** el caso lleva marcadores `@1`, `@2`…; en GitHub el usuario arrastra las imágenes al issue en el orden indicado. La automatización revisa que estén todas, las descarga a `cases/img/` al aprobar el caso y reemplaza los marcadores.
- **Enlace para compartir:** va sin imágenes subidas, porque no caben en un enlace.

En el JSON, `img` acepta una ruta `cases/img/…`, una URL `https://` o una imagen incrustada (`data:image/…`), y puede ser un objeto con una imagen por estado (`{"inicial": "…", "*": "…"}`). `cap` es el pie de imagen. Usa solo imágenes propias, de dominio público o con licencia que permita compartirlas, y sin datos que identifiquen al paciente.

## Estadísticas de uso

El sitio publicado en GitHub Pages envía conteos anónimos a GoatCounter (sin cookies ni datos personales). En el panel `https://ernestochale.goatcounter.com` se ven:

- visitas por día, país, dispositivo y de dónde llegan;
- eventos por caso: `caso/<id>/inicio`, `caso/<id>/objetivo` (llegó al objetivo terapéutico), `caso/<id>/terminado` y `caso/<id>/fallecio`.

GoatCounter no recibe nombres, correos, puntajes ni respuestas (los puntajes van al registro anónimo de partidas; ver abajo). Para usar otro panel, cambia la dirección en `index.html` (busca `goatcounter`).

## Registro anónimo de partidas y estudio de aprendizaje

Cada partida terminada se guarda de forma anónima en una hoja de Google, con o sin cuenta y sin pedir permiso previo, para saber cómo se resuelven los casos y mejorarlos:

- **Fila `caso`:** caso, especialidad, puntaje, minutos, desenlace (objetivo, terminado o falleció), si acertó diagnóstico y destino, acciones críticas cumplidas con su minuto, errores con su minuto y la secuencia completa de acciones.
- **Fila `preguntas`:** aciertos y respuesta elegida en cada pregunta tipo ENARM.
- **Identificador:** cada navegador recibe un código aleatorio (`participante`) para unir las partidas de una misma persona sin saber quién es. No se envían nombre, correo, notas ni contraseña.

**Estudio:** al terminar su primer caso, cada persona ve una invitación al estudio de aprendizaje. Si acepta, elige su etapa (pregrado, internado, servicio social, ENARM, residencia u otro), que se guarda en la columna `nivel`. Para un estudio, analiza solo las filas con `nivel` lleno: son las de quienes dieron su consentimiento.

**Pie de página:** se puede entrar o salir del estudio, y con «No registrar mis partidas» dejar de enviar cualquier dato. El registro solo funciona en el sitio publicado y si `ESTUDIO_URL` tiene dirección; vacío, queda apagado.

**Activarlo (una vez):**

1. Abre la hoja «Pulso · Estudio de aprendizaje (registros)» (pestaña `Registros`, con los encabezados en la fila 1).
2. **Extensiones → Apps Script**, borra lo que haya y pega `estudio/apps-script.gs`. Guarda.
3. **Implementar → Nueva implementación → Aplicación web**. «Ejecutar como»: tú; «Quién tiene acceso»: cualquier usuario. Autoriza.
4. Copia la URL que termina en `/exec` y ponla en `const ESTUDIO_URL=''` en `index.html`.

Para publicar resultados, consulta antes al comité de ética en investigación de tu institución y prepara un aviso de privacidad. Cualquiera puede enviar datos a la URL, así que revisa la hoja antes de analizarla.

## Sonido

El monitor hace un pitido por latido cuyo tono baja con la saturación, como un oxímetro real, y suena alarma media cuando algún signo sale de rango y alarma alta en paro. También hay tonos al recibir resultados, al cometer un error, al alcanzar el objetivo y si el paciente fallece. Se apaga con el botón «Sonido» del monitor. Todo se genera con Web Audio, sin archivos de audio.

## Agregar desde un DOI

En «Agregar caso» → «Desde un DOI», pega el DOI (o el enlace doi.org). La app, sin IA:

- busca el artículo en Europe PMC y, si no está, en Crossref (título, autores, revista, año, resumen y enlace al texto completo si es de acceso abierto);
- extrae del resumen, por patrones, edad, sexo, FC, PA, FR, SpO₂ y temperatura;
- arma un borrador del caso con esos datos y la referencia ya citada;
- copia la instrucción para Claude con el artículo y el resumen incluidos.

Convertir el artículo en un caso jugable (estados, decisiones, errores, retroalimentación) requiere que alguien lo interprete: tú completando el borrador o Claude con la instrucción. Esta función necesita internet, así que solo funciona en la app publicada en GitHub Pages.

## Crear casos a partir de artículos, libros o casos

Mándale el material a Claude con esta instrucción:

> Convierte este material en un caso para Pulso (formato v1, JSON). Incluye estados que evolucionen con el tiempo, interrogatorio, exploración, estudios con resultados por estado, tratamientos con efectos y errores, acciones críticas, diagnóstico con distractores y retroalimentación con referencias.

## Formato del caso (v1)

| Campo | Qué es |
|---|---|
| `id`, `title`, `specialty`, `level`, `source`, `setting` | Datos del caso |
| `patient` | `name`, `age`, `sex`, `weight`, `cc` (motivo de consulta) |
| `start` | Id del estado inicial |
| `states` | Cada estado: `label`, `v` (hr, sbp, dbp, rr, spo2, t), `rhythm` (`sinus`, `st`, `ectopia`, `fv`, `asistolia`), `d` (descripción), `worse: {after, to}` (minutos sin intervención y estado al que empeora), `goal: true` (objetivo terapéutico), `end: "muerte"` |
| `history` | `{id, q, a}` |
| `exam` | `{id, n, f}` |
| `tests` | `{id, n, min, r}`; `r` es texto o un objeto con un resultado por estado y `"*"` por defecto. Con `min` mayor a 5 el resultado llega después, como orden pendiente |
| `treatments` | `{id, n, min, goto, when, effects, harm: {when, msg}, delay, needs, note}`. `effects` es una lista `{when, ifDone, goto, note}`: se aplica el primer efecto cuyo estado (`when`) y acciones previas (`ifDone`) coincidan |
| `disposition` | Opcional: `{options, correct, why}`; `correct` puede ser un índice o una lista. Sin `options` se usa la lista estándar de destinos |
| `diagnosis` | `{options: [...], correct: índice}` |
| `scoring.critical` | `{label, a: [ids], by: minutos, before: id, w: peso}` |
| `scoring.avoid` | `{state, label}`: estados que el estudiante debe evitar |
| `img`, `cap` | En `patient`, `exam[]` y `tests[]`: imagen (texto o una por estado) y su pie |
| `debrief` | `{summary, points: [...], refs: [...]}` |

Puntaje: porcentaje de acciones críticas cumplidas, −10 por cada error con riesgo, −10 por diagnóstico incorrecto y −30 si el paciente muere.

Los casos incluidos son material educativo de ejemplo. No sustituyen guías clínicas ni el juicio médico.

## Claude en GitHub

- **Instrucciones del proyecto:** `CLAUDE.md` explica la arquitectura, el formato y las reglas clínicas para cualquier sesión de Claude.
- **@claude:** escribe `@claude` en un issue o comentario (por ejemplo, «@claude agrega un caso de preeclampsia con sulfato de magnesio») y Claude abre un pull request. Solo responde al dueño y a colaboradores. Necesita un secreto del repositorio: `CLAUDE_CODE_OAUTH_TOKEN` (con una suscripción de Claude, se genera con `claude setup-token` en Claude Code) o `ANTHROPIC_API_KEY`. También hay que instalar la app de Claude para GitHub en el repo. La forma más sencilla de dejar todo listo es correr `/install-github-app` dentro de Claude Code. Guía oficial: https://code.claude.com/docs/en/github-actions
- **Mejora semanal:** una tarea programada revisa issues y la app, y deja mejoras como pull request para aprobar.

## App en el celular

En el sitio publicado aparece «Instalar app» (Android y computadora); en iPhone: Compartir → «Agregar a pantalla de inicio». Funciona sin internet con lo ya visitado.

## Preguntas tipo ENARM y repaso con Anki

Al cerrar un caso hay preguntas de opción múltiple sobre el paciente (`quiz`). Las acciones críticas que faltaron, los errores y las preguntas falladas se convierten en tarjetas que se guardan en el perfil y se descargan como `.txt` para Anki (Archivo → Importar), en mazos `Pulso::Especialidad::Caso`.


## Modelo de sostenibilidad y colaboraciones

Pulso contempla un modelo freemium, sujeto a validación con estudiantes, docentes e instituciones:

- **Pulso Gratis:** acceso a la simulación esencial, biblioteca inicial y herramientas básicas de aprendizaje.
- **Pulso Pro:** propuesta de precio piloto de referencia de **$69 MXN al mes**, todavía no habilitada. La propuesta contempla una biblioteca ampliada, rutas por especialidad, analítica de desempeño, herramientas avanzadas del cuaderno y práctica orientada a ENARM.
- **Pulso Institucional:** licencias por grupo, semestre o institución, con desarrollo futuro de panel docente, seguimiento de cohortes, reportes agregados y casos personalizados. Se cotizará de acuerdo con el alcance.

Estas propuestas ya no se muestran en la aplicación (se retiró la página «Planes»). No existe actualmente procesamiento de pagos ni una suscripción activa. La cifra de Pulso Pro es orientativa y deberá validarse antes de ofrecerse comercialmente.

### Publicidad y patrocinio

Pulso puede recibir propuestas de publicidad o colaboración de editoriales académicas, plataformas educativas, centros de simulación, congresos, cursos, tecnología médica y organizaciones afines a la formación en salud. Los formatos potenciales incluyen espacios patrocinados en la página de inicio, difusión de actividades académicas, patrocinio de colecciones educativas y campañas por periodo. Las tarifas y disponibilidad se acuerdan mediante cotización.

Criterios editoriales y de privacidad:

- Todo contenido pagado debe identificarse claramente como publicidad o colaboración.
- No se insertarán anuncios en el monitor, las decisiones terapéuticas, los resultados ni la retroalimentación de los casos.
- El patrocinio no condiciona recomendaciones clínicas, inclusión en casos ni conclusiones científicas.
- No se venderán datos personales ni notas del cuaderno, ni se segmentará publicidad con información clínica o desempeño individual.

### Hoja de ruta hacia Pulso 1.0

1. Ampliar la biblioteca a 20–30 casos clínicos revisados, con referencias y objetivos de aprendizaje.
2. Diseñar cuentas sincronizadas con autenticación y respaldo seguros.
3. Incorporar analítica de aprendizaje por tema, especialidad y competencia, con controles de privacidad.
4. Desarrollar herramientas institucionales: administración de casos, cohortes, panel docente y reportes agregados.
5. Perfeccionar la experiencia móvil.
6. Establecer un proceso editorial de revisión, actualización y mantenimiento de casos.

Estas funciones son objetivos de desarrollo y no deben anunciarse como disponibles hasta que estén implementadas y verificadas.

## Interacción clínica inmersiva

La vista de simulación incorpora herramientas contextuales para practicar la atención:

- **Diálogo con el paciente:** las preguntas se construyen a partir de `history`; las respuestas son las escritas en el caso, consumen el tiempo configurado y se agregan al expediente.
- **Comunicación con enfermería:** permite consultar situación, signos vitales, estudios pendientes e intervenciones ya registradas. Los reportes se derivan del estado del simulador y no agregan hallazgos clínicos nuevos.
- **Exploración por regiones:** un mapa anatómico permite filtrar los elementos existentes en `exam`. La selección de un hallazgo utiliza el flujo habitual de exploración y su tiempo simulado.
- **Equipo de la habitación:** los puntos interactivos de paciente, monitor, acceso intravenoso y oxígeno abren el módulo correspondiente. Las acciones disponibles proceden de `treatments`; si el caso no contiene una indicación relacionada, no se inventa una.
- **Razonamiento clínico:** durante el caso se pueden documentar representación del problema, diagnóstico diferencial, justificación de decisiones y plan de reevaluación. Estas notas permanecen en memoria de la sesión y se muestran en la revisión final; no se envían a servicios externos.
- **Evaluación del desempeño:** el cierre desglosa priorización, seguridad, diagnóstico, destino, desenlace y reevaluaciones. El puntaje continúa dependiendo de `scoring`, los errores registrados y las respuestas de diagnóstico/destino del caso. El texto libre de razonamiento no recibe una calificación automática.

Las interacciones se adaptan a los datos disponibles en cada caso. La representación anatómica es un recurso de navegación educativa y no sustituye una exploración física real ni una valoración supervisada.

## Licencia y autoría

© 2026 Alejandro Ernesto Chale de la Cruz.

- **Código:** licencia MIT (`LICENSE`).
- **Casos clínicos:** licencia CC BY-NC-SA 4.0 (`LICENSE-CASOS.md`). Se pueden usar y adaptar para estudiar o enseñar citando a Pulso y al autor del caso, pero no venderlos ni usarlos con fines comerciales, y las versiones modificadas deben compartirse con la misma licencia.
- **En la app:** el pie de página muestra el aviso de autoría y licencias. Al final de cada caso aparece «Caso © autor · Pulso · Licencia CC BY-NC-SA 4.0». Al copiar o exportar un caso, el JSON incluye `license` y `copyright`.
- **Casos de otras personas:** quien envía un caso a la biblioteca conserva su autoría y acepta publicarlo con esta licencia.
- **Al compartir el enlace:** la página trae metadatos para la vista previa en WhatsApp, Facebook y TikTok (título, descripción e ícono).
