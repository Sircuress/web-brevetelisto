// logic.js - Lógica de negocio y validaciones de BreveteListo

function currentStage(u) {
  if (!u || !Array.isArray(u.progress)) return 0;
  const p = u.progress.find(x => x.status !== 'APROBADO');
  return p ? p.stage : 0;
}

function progressPct(u) {
  if (!u || !Array.isArray(u.progress) || u.progress.length === 0) return 0;
  return Math.round((u.progress.filter(p => p.status === 'APROBADO').length / 4) * 100);
}

function stageUnlocked(u, n) {
  if (n === 1) return true;
  if (!u || !Array.isArray(u.progress) || !u.progress[n - 2]) return false;
  return u.progress[n - 2].status === 'APROBADO';
}

function isActiveAppt(status) {
  return ['AGENDADA', 'CONFIRMADA', 'REPROGRAMADA'].includes(status);
}

function validateDni(dni) {
  return typeof dni === 'string' && /^\d{8}$/.test(dni.trim());
}

function validateRegistration({ nom, ape, dni, email, pass }) {
  if (!nom || !ape || !dni || !email || !pass) {
    return { valid: false, error: 'Completa todos los campos obligatorios.' };
  }
  if (!validateDni(dni)) {
    return { valid: false, error: 'El DNI debe tener 8 dígitos numéricos.' };
  }
  if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email.trim())) {
    return { valid: false, error: 'Correo electrónico inválido.' };
  }
  if (pass.length < 6) {
    return { valid: false, error: 'La contraseña debe tener al menos 6 caracteres.' };
  }
  return { valid: true };
}

function canUserBookStage(user, appts) {
  const cs = currentStage(user);
  if (cs === 0 || !stageUnlocked(user, cs)) return false;
  const stageObserved = user.progress[cs - 1].status === 'OBSERVADO';
  const hasActive = appts.some(a => a.dni === user.dni && a.stage === cs && isActiveAppt(a.status));
  const hasDonePending = appts.some(a => a.dni === user.dni && a.stage === cs && a.status === 'ASISTIO') && !stageObserved;
  return !hasActive && !hasDonePending;
}

// Exportar para Node.js (pruebas) y dejar disponible globalmente en el navegador
if (typeof module !== 'undefined' && module.exports) {
  module.exports = {
    currentStage,
    progressPct,
    stageUnlocked,
    isActiveAppt,
    validateDni,
    validateRegistration,
    canUserBookStage
  };
}