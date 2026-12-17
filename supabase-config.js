/* Configuración pública de Supabase para Pulso.
 * La publishable key está diseñada para clientes web. La seguridad depende de RLS.
 * Nunca colocar aquí una secret key ni service_role.
 */
(() => {
  const client = window.supabase;
  if (!client?.createClient) {
    console.error('No se pudo cargar el cliente de Supabase.');
    return;
  }
  window.PULSO_SUPABASE = client.createClient(
    'https://lzxlpgwhocylqqmkvdxl.supabase.co',
    'sb_publishable_mJXyi5EU-RZT0Uf8vsqcIA__16UwX8B',
    {
      auth: {
        autoRefreshToken: true,
        persistSession: true,
        detectSessionInUrl: true
      }
    }
  );
})();
