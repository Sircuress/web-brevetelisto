const { describe, it } = require('node:test');
const assert = require('node:assert/strict');

const BASE_URL = process.env.API_BASE_URL || 'http://localhost/brevetelisto/api.php';

describe('Pruebas de Integración · API REST + MySQL', () => {
  it('GET ?resource=init debe retornar estado 200 y las 12 clínicas desde MySQL', async () => {
    const res = await fetch(`${BASE_URL}?resource=init`);
    const json = await res.json();

    assert.equal(res.status, 200);
    assert.equal(json.ok, true);
    assert.ok(Array.isArray(json.data.clinics));
    assert.equal(json.data.clinics.length, 12);
    assert.ok(json.data.clinics[0].latitud !== null, 'Las clínicas deben incluir coordenadas');
  });

  it('POST ?resource=login debe rechazar credenciales incorrectas con HTTP 401', async () => {
    const res = await fetch(`${BASE_URL}?resource=login`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ dni: '71234567', pass: 'clave_erronea' })
    });
    const json = await res.json();

    assert.equal(res.status, 401);
    assert.equal(json.ok, false);
  });

  it('POST ?resource=login debe autenticar usuario válido y devolver sus datos', async () => {
    const res = await fetch(`${BASE_URL}?resource=login`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ dni: '71234567', pass: 'user123' })
    });
    const json = await res.json();

    assert.equal(res.status, 200);
    assert.equal(json.ok, true);
    assert.equal(json.dni, '71234567');
  });

  it('PUT ?resource=resultados debe bloquear acceso sin sesión de administrador (HTTP 401)', async () => {
    const res = await fetch(`${BASE_URL}?resource=resultados`, {
      method: 'PUT',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ dni: '71234567', stage: 2, status: 'APROBADO' })
    });
    const json = await res.json();

    assert.equal(res.status, 401);
    assert.equal(json.ok, false);
  });
});