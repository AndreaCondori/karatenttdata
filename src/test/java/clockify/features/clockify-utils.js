// Helper functions para tests de Clockify

// Validar estructura de un time entry
function validateTimeEntryStructure(entry) {
  var required = ['id', 'workspaceId', 'userId', 'description', 'start', 'end', 'billable'];
  for (var i = 0; i < required.length; i++) {
    if (entry[required[i]] === undefined || entry[required[i]] === null) {
      return false;
    }
  }
  return true;
}

// Obtener hora actual en formato ISO 8601
function getCurrentTimeISO() {
  var now = new Date();
  return now.toISOString();
}

// Obtener hora en X minutos a partir de ahora
function getTimeAfterMinutes(minutes) {
  var now = new Date();
  var future = new Date(now.getTime() + minutes * 60000);
  return future.toISOString();
}

// Validar formato ISO 8601
function isValidISO8601(dateString) {
  var regex = /^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}Z?$/;
  return regex.test(dateString);
}

// Generar descripción de time entry con timestamp
function generateDescription(prefix) {
  var timestamp = new Date().getTime();
  return prefix + ' (' + timestamp + ')';
}

// Calcular diferencia de tiempo en minutos
function calculateDurationMinutes(startISO, endISO) {
  var start = new Date(startISO);
  var end = new Date(endISO);
  return (end - start) / 60000;
}

// Exportar funciones
var ClockifyUtils = {
  validateTimeEntryStructure: validateTimeEntryStructure,
  getCurrentTimeISO: getCurrentTimeISO,
  getTimeAfterMinutes: getTimeAfterMinutes,
  isValidISO8601: isValidISO8601,
  generateDescription: generateDescription,
  calculateDurationMinutes: calculateDurationMinutes
};
