const { describe, it } = require('node:test');
const assert = require('node:assert/strict');
const {
  currentStage,
  progressPct,
  stageUnlocked,
  isActiveAppt,
  validateDni,
  validateRegistration,
  canUserBookStage
} = require('../logic.js');

describe('Pruebas Unitarias · Módulo de Progreso y Etapas', () => {
  const userEtapa2 = {
    dni: '71234567',
    progress: [
      { stage: 1, status: 'APROBADO' },
      { stage: 2, status: 'EN_PROCESO' },
      { stage: 3, status: 'PENDIENTE' },
      { stage: 4, status: 'PENDIENTE' }
    ]
  };

  const userCompletado = {
    dni: '73456789',
    progress: [
      { stage: 1, status: 'APROBADO' },
      { stage: 2, status: 'APROBADO' },
      { stage: 3, status: 'APROBADO' },
      { stage: 4, status: 'APROBADO' }
    ]
  };

  it('Debe identificar correctamente la etapa actual en curso', () => {
    assert.equal(currentStage(userEtapa2), 2);
  });

  it('Debe retornar 0 cuando las 4 etapas están aprobadas', () => {
    assert.equal(currentStage(userCompletado), 0);
  });

  it('Debe calcular el porcentaje exacto de avance', () => {
    assert.equal(progressPct(userEtapa2), 25);
    assert.equal(progressPct(userCompletado), 100);
  });

  it('Debe bloquear etapas posteriores si la anterior no está aprobada', () => {
    assert.equal(stageUnlocked(userEtapa2, 1), true);
    assert.equal(stageUnlocked(userEtapa2, 2), true);
    assert.equal(stageUnlocked(userEtapa2, 3), false);
    assert.equal(stageUnlocked(userEtapa2, 4), false);
  });
});

describe('Pruebas Unitarias · Validaciones de Registro y Citas', () => {
  it('Debe validar formato de DNI peruano (8 dígitos numéricos)', () => {
    assert.equal(validateDni('71234567'), true);
    assert.equal(validateDni('12345'), false);
    assert.equal(validateDni('7123456A'), false);
  });

  it('Debe rechazar registros con contraseñas menores a 6 caracteres', () => {
    const res = validateRegistration({
      nom: 'Juan', ape: 'Pérez', dni: '71234567', email: 'juan@test.com', pass: '123'
    });
    assert.equal(res.valid, false);
  });

  it('Debe impedir agendar una segunda cita activa en la misma etapa', () => {
    const user = {
      dni: '71234567',
      progress: [{ stage: 1, status: 'EN_PROCESO' }]
    };
    const apptsActiva = [{ dni: '71234567', stage: 1, status: 'AGENDADA' }];
    const apptsCancelada = [{ dni: '71234567', stage: 1, status: 'CANCELADA' }];

    assert.equal(canUserBookStage(user, apptsActiva), false);
    assert.equal(canUserBookStage(user, apptsCancelada), true);
  });

  it('Debe permitir reagendar si la etapa resultó OBSERVADA tras asistir', () => {
    const userObs = {
      dni: '72345678',
      progress: [{ stage: 1, status: 'OBSERVADO' }]
    };
    const apptsAsistio = [{ dni: '72345678', stage: 1, status: 'ASISTIO' }];
    assert.equal(canUserBookStage(userObs, apptsAsistio), true);
  });
});