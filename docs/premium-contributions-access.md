# Aportaciones y desbloqueos Premium

## Modelo funcional

1. El usuario autenticado envía un caso clínico y su archivo JSON se guarda en el bucket privado `case-submissions`.
2. La aportación queda en estado `pending`; el archivo original no se publica en el catálogo.
3. Un administrador con `profiles.is_admin = true` revisa la aportación.
4. Al aprobarla, `admin_review_case_submission` crea exactamente un crédito en la misma transacción.
5. El usuario consume el crédito al elegir un caso publicado con `access_tier = 'premium'`. `redeem_contribution_credit` crea un entitlement permanente y marca el crédito como consumido en una sola transacción.
6. El equipo puede editar el caso aportado después de la aprobación; la edición no condiciona el crédito.

## Controles

- Los archivos de aportación y los casos Premium viven en buckets privados.
- El usuario sólo puede insertar y consultar sus propias aportaciones, créditos y desbloqueos.
- El cliente no puede cambiar el estado de una aportación ni crear créditos o desbloqueos directamente.
- La revisión requiere `profiles.is_admin = true`; la función comprueba el permiso en servidor.
- Las funciones de revisión y canje son transaccionales, autentican al usuario y no dependen de datos del navegador.
- Los desbloqueos concedidos por aportación no caducan al terminar una suscripción.

## Despliegue pendiente

La migración `20261217233000_premium_contributions_access.sql` está preparada en esta rama. No se ha aplicado a Producción ni se han migrado o eliminado casos públicos.

Antes de habilitar la experiencia completa:

1. Revisar y aplicar la migración en Supabase.
2. Habilitar el perfil administrativo del responsable autorizado.
3. Identificar explícitamente los 15 casos complejos de muestra gratuita.
4. Registrar el catálogo y comprobar los archivos Premium en Storage privado.
5. Desplegar el endpoint server-side que entrega contenido Premium sólo a suscriptores vigentes o usuarios con entitlement.
6. Integrar formularios de aportación, revisión y canje en Pulso.
7. Probar con cuentas de prueba, incluyendo denegaciones RLS, aprobación duplicada, canje sin crédito, canje de un caso ya desbloqueado y persistencia del entitlement.

No activar cobros ni publicar cambios en `main` como parte de esta etapa.
