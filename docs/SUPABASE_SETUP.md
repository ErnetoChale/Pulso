# Preparar Supabase para Pulso

Esta rama contiene la base de infraestructura; no activa pagos ni Premium en el sitio publicado. Primero crea el proyecto y aplica el esquema; después conectaremos la interfaz y las funciones seguras.

## 1. Crear el proyecto

1. Abre https://supabase.com/dashboard y crea una cuenta o inicia sesión.
2. Selecciona **New project**.
3. Organización: crea una para Pulso o usa tu organización personal.
4. Nombre sugerido: **Pulso Producción**.
5. Región: selecciona **South America (São Paulo)** si aparece disponible; es una región razonable para México por cercanía. Si no aparece, elige la región disponible más cercana.
6. Genera una contraseña de base de datos larga y única. Guárdala en un gestor de contraseñas; no la compartas en GitHub ni en el chat.
7. Elige el plan **Free** para comenzar y espera a que el proyecto termine de aprovisionarse.

Aviso: el plan Free puede pausar proyectos con una semana de inactividad y tiene límites de base de datos, almacenamiento y transferencia. Antes de vender suscripciones a escala, evaluaremos el plan Pro y la continuidad del servicio.

## 2. Aplicar el esquema de Pulso

1. En el proyecto, abre **SQL Editor**.
2. Selecciona **New query**.
3. Abre el archivo `supabase/migrations/0001_pulso_foundation.sql` de esta rama.
4. Copia todo su contenido en SQL Editor y pulsa **Run**.
5. Comprueba en **Table Editor** que aparezcan: `profiles`, `subscriptions`, `payment_requests`, `case_catalog` y `activity_events`.
6. En **Storage**, comprueba que existan los buckets privados `payment-proofs` y `premium-cases`.

El esquema aplica Row Level Security. Los clientes no pueden aprobar pagos, cambiar su plan ni leer casos Premium directamente.

## 3. Configurar Auth

1. Abre **Authentication → URL Configuration**.
2. En Site URL coloca la URL de GitHub Pages de Pulso: `https://ernetochale.github.io/Pulso/`.
3. Añade esa URL y las rutas de retorno que usemos a **Redirect URLs**.
4. En **Authentication → Providers → Email**, deja habilitado Email.
5. Para pruebas, puedes desactivar temporalmente la confirmación de correo solo en un entorno de prueba; antes de producción debe quedar habilitada y con correo transaccional fiable.

## 4. Obtener los datos de conexión

En **Project Settings → API Keys** o en el cuadro **Connect**, copia únicamente:
- Project URL.
- Publishable key (empieza con `sb_publishable_`).

La publishable key está diseñada para el navegador, siempre junto con RLS. **Nunca copies la Secret key / service_role en `index.html`, GitHub Pages, variables públicas ni mensajes.** La clave secreta solo se configurará como secreto de Edge Functions cuando implementemos la aprobación administrativa.

No pegues aquí contraseñas ni claves secretas. Cuando termines, puedes compartir solo la Project URL y la publishable key, o indicarme que ya están listas y te guío para agregarlas de forma segura.

## 5. Qué conectaremos después

- Registro/inicio de sesión real con Supabase Auth.
- Migración gradual desde las cuentas locales: no borraremos ni sobreescribiremos los datos locales sin una estrategia de migración.
- Catálogo público de casos gratuitos y entrega de casos Premium desde Storage privado tras verificar la suscripción.
- Solicitud de pago, referencia única y carga privada de comprobante.
- Panel de administración protegido para verificar transferencia contra el movimiento bancario real.
- Al aprobar una solicitud, una Edge Function activa la suscripción por 30 días y registra quién la aprobó.
- El objetivo operativo será revisar en un máximo de 48 horas; el comprobante por sí solo no prueba que el dinero haya llegado.
- Registro de uso anónimo separado del estudio educativo, cuyo consentimiento debe seguir siendo voluntario.

## Seguridad y privacidad

No subas datos clínicos identificables de pacientes. Los casos deben estar anonimizados y contar con los permisos/licencias necesarios. No almacenes información bancaria sensible del pagador más allá de lo necesario para conciliar el pago. Conserva los comprobantes solo durante el plazo justificado y define una política de eliminación.

## Estado

La migración crea tablas, políticas RLS y buckets privados. Todavía no implementa la integración de interfaz, las Edge Functions ni el flujo de pagos. No se debe anunciar Premium como disponible hasta completar y probar esas fases.
