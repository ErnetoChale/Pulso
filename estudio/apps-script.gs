// Pulso · Estudio de aprendizaje
// Recibe los registros anónimos que manda la app y los agrega a la hoja «Registros».
// Instalación: en la hoja de cálculo, Extensiones → Apps Script, pega este archivo,
// Implementar → Nueva implementación → Aplicación web, «Ejecutar como: yo» y
// «Quién tiene acceso: cualquier usuario». Copia la URL que termina en /exec
// y ponla en ESTUDIO_URL dentro de index.html.

const HOJA = 'Registros';

function doPost(e) {
  const lock = LockService.getScriptLock();
  lock.waitLock(10000);
  try {
    const d = JSON.parse((e && e.postData && e.postData.contents) || '{}');
    if (d.v !== 1 || !d.participante || !d.tipo) return ContentService.createTextOutput('ignorado');
    const hoja = SpreadsheetApp.getActiveSpreadsheet().getSheetByName(HOJA);
    const columnas = hoja.getRange(1, 1, 1, hoja.getLastColumn()).getValues()[0];
    const fila = columnas.map(function (k) {
      const v = d[k];
      if (v === undefined || v === null) return '';
      if (typeof v === 'number' || typeof v === 'boolean') return v;
      const t = String(v).slice(0, 5000);
      return /^[=+\-@]/.test(t) ? "'" + t : t; // evita que un texto se interprete como fórmula
    });
    hoja.appendRow(fila);
    return ContentService.createTextOutput('ok');
  } catch (err) {
    return ContentService.createTextOutput('error');
  } finally {
    lock.releaseLock();
  }
}
