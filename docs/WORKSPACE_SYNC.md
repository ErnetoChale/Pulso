# Sincronización del espacio de trabajo

La tabla `public.user_workspaces` guarda el historial de casos completados, los casos personalizados y las tarjetas de estudio de cada cuenta.

## Seguridad
- RLS está habilitado.
- Cada usuario solo puede seleccionar, insertar y actualizar la fila cuyo `user_id` coincide con `auth.uid()`.
- El navegador usa únicamente la publishable key; nunca se expone una secret key ni `service_role`.
- No se almacena información clínica identificable de pacientes.

## Comportamiento
- Los datos locales se conservan y siguen escribiéndose en el navegador.
- Al iniciar sesión, Pulso combina los datos remotos con los locales sin borrar registros existentes.
- El usuario puede importar explícitamente datos de un perfil local anterior; el perfil de origen permanece intacto.
- Los cambios se envían a Supabase con una breve espera para agrupar escrituras.
- Los datos locales no se eliminan después de sincronizar.
- La sincronización de espacios de trabajo de más de 4 MB se pospone; las imágenes y archivos grandes deben migrarse a Storage en una fase posterior.

## Verificación
1. Iniciar sesión con una cuenta confirmada.
2. Completar un caso o crear/editar un caso personalizado.
3. Revisar que exista una fila propia en `user_workspaces`.
4. Abrir Pulso en otro dispositivo, iniciar sesión con la misma cuenta y comprobar que aparecen los datos.
5. No borrar los datos del primer dispositivo hasta verificar la sincronización en el segundo.
