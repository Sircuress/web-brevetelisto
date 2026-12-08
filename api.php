<?php
session_start();

header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    exit(0);
}

// 1. CONEXIÓN A MYSQL (Soporta variables de entorno en la nube y XAMPP local)
$host = getenv('MYSQLHOST') ?: getenv('DB_HOST') ?: "127.0.0.1";
$port = getenv('MYSQLPORT') ?: getenv('DB_PORT') ?: "3306";
$db   = getenv('MYSQLDATABASE') ?: getenv('DB_NAME') ?: "brevetelisto_db";
$user = getenv('MYSQLUSER') ?: getenv('DB_USER') ?: "root";
$pass = getenv('MYSQLPASSWORD') ?: getenv('DB_PASS') ?: "";

try {
    $pdo = new PDO("mysql:host=$host;port=$port;dbname=$db;charset=utf8mb4", $user, $pass, [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC
    ]);
} catch (PDOException $e) {
    http_response_code(500);
    echo json_encode(["ok" => false, "error" => "Error de conexión a BD: " . $e->getMessage()]);
    exit;
}

try {
    $pdo = new PDO("mysql:host=$host;dbname=$db;charset=utf8mb4", $user, $pass, [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC
    ]);
} catch (PDOException $e) {
    http_response_code(500);
    echo json_encode(["ok" => false, "error" => "Error de conexión a BD: " . $e->getMessage()]);
    exit;
}

$method   = $_SERVER['REQUEST_METHOD'];
$resource = $_GET['resource'] ?? ''; // Ej: auth, citas, usuarios, resultados, init
$id       = $_GET['id'] ?? null;
$input    = json_decode(file_get_contents("php://input"), true) ?? [];

// Middleware de seguridad: verificar sesión y rol
function requireAuth() {
    if (!isset($_SESSION['user_dni'])) {
        http_response_code(401);
        echo json_encode(["ok" => false, "error" => "No autorizado. Inicia sesión primero."]);
        exit;
    }
}

function requireAdmin() {
    requireAuth();
    if (($_SESSION['user_rol'] ?? '') !== 'ADMINISTRADOR') {
        http_response_code(403);
        echo json_encode(["ok" => false, "error" => "Acceso denegado. Se requiere rol de Administrador."]);
        exit;
    }
}

function getFullState($pdo) {
    $users = $pdo->query("SELECT dni, nombres AS nom, apellidos AS ape, email, telefono AS tel, categoria AS cat, rol, activo, created_at AS createdAt FROM usuarios")->fetchAll();
    $allProg = $pdo->query("SELECT dni_usuario, etapa AS stage, estado AS status, resultado AS result, observacion AS obs, fecha_evaluacion AS date FROM progreso_etapas ORDER BY etapa ASC")->fetchAll();

    $progByDni = [];
    foreach ($allProg as $p) {
        $dni = $p['dni_usuario'];
        unset($p['dni_usuario']);
        $p['stage'] = (int)$p['stage'];
        $progByDni[$dni][] = $p;
    }

    foreach ($users as &$u) {
        $u['activo'] = (bool)$u['activo'];
        $u['progress'] = $progByDni[$u['dni']] ?? [];
    }

    $appts = $pdo->query("SELECT id, dni_usuario AS dni, etapa AS stage, lugar AS place, clinica_id AS clinicId, fecha AS date, TIME_FORMAT(hora, '%H:%i') AS time, estado AS status FROM citas")->fetchAll();
    foreach ($appts as &$a) {
        $a['id'] = (int)$a['id'];
        $a['stage'] = (int)$a['stage'];
        $a['clinicId'] = $a['clinicId'] ? (int)$a['clinicId'] : null;
    }

    $clinics = $pdo->query("SELECT id, nombre, distrito AS dist, direccion AS dir, telefono AS tel, horario AS hor, CONCAT('S/ ', FORMAT(precio, 0)) AS precio, rating, latitud, longitud FROM clinicas")->fetchAll();
foreach ($clinics as &$c) {
    $c['id'] = (int)$c['id'];
    $c['rating'] = (float)$c['rating'];
    $c['latitud'] = (float)$c['latitud'];
    $c['longitud'] = (float)$c['longitud'];
}

    return ["users" => $users, "appts" => $appts, "clinics" => $clinics];
}

// ============================================================
// ENRUTADOR RESTful (GET, POST, PUT, DELETE)
// ============================================================
try {
    switch ($method) {

        // -------------------- GET (Lectura) --------------------
        case 'GET':
            if ($resource === 'init') {
                echo json_encode([
                    "ok" => true,
                    "sessionDni" => $_SESSION['user_dni'] ?? null,
                    "data" => getFullState($pdo)
                ]);
            } elseif ($resource === 'logout') {
                session_destroy();
                echo json_encode(["ok" => true]);
            } else {
                http_response_code(404);
                echo json_encode(["ok" => false, "error" => "Recurso GET no encontrado"]);
            }
            break;

        // -------------------- POST (Creación y Auth) --------------------
        case 'POST':
            if ($resource === 'login') {
                $dni  = trim($input['dni'] ?? '');
                $pass = $input['pass'] ?? '';

                $stmt = $pdo->prepare("SELECT * FROM usuarios WHERE dni = ?");
                $stmt->execute([$dni]);
                $user = $stmt->fetch();

                if (!$user) {
                    http_response_code(401);
                    echo json_encode(["ok" => false, "error" => "DNI o contraseña incorrectos."]);
                    break;
                }

                // Verificar hash Bcrypt (o migrar automáticamente si aún era texto plano de semilla)
                $validPass = false;
                if (password_verify($pass, $user['password'])) {
                    $validPass = true;
                } elseif ($user['password'] === $pass) {
                    $validPass = true;
                    $newHash = password_hash($pass, PASSWORD_BCRYPT);
                    $pdo->prepare("UPDATE usuarios SET password = ? WHERE dni = ?")->execute([$newHash, $dni]);
                }

                if (!$validPass) {
                    http_response_code(401);
                    echo json_encode(["ok" => false, "error" => "DNI o contraseña incorrectos."]);
                    break;
                }

                if ((int)$user['activo'] === 0) {
                    http_response_code(403);
                    echo json_encode(["ok" => false, "error" => "Tu cuenta está desactivada. Comunícate con la MML."]);
                    break;
                }

                // Guardar sesión segura en el servidor
                $_SESSION['user_dni'] = $user['dni'];
                $_SESSION['user_rol'] = $user['rol'];

                echo json_encode(["ok" => true, "dni" => $user['dni'], "data" => getFullState($pdo)]);

            } elseif ($resource === 'register') {
                $dni   = trim($input['dni'] ?? '');
                $nom   = trim($input['nom'] ?? '');
                $ape   = trim($input['ape'] ?? '');
                $email = trim($input['email'] ?? '');
                $tel   = trim($input['tel'] ?? '');
                $cat   = $input['cat'] ?? 'A-I';
                $pass  = $input['pass'] ?? '';

                $check = $pdo->prepare("SELECT dni FROM usuarios WHERE dni = ? OR email = ?");
                $check->execute([$dni, $email]);
                if ($check->fetch()) {
                    http_response_code(409);
                    echo json_encode(["ok" => false, "error" => "Ya existe una cuenta con ese DNI o correo."]);
                    break;
                }

                // Encriptar contraseña con Bcrypt antes de guardar
                $hashedPass = password_hash($pass, PASSWORD_BCRYPT);

                $pdo->beginTransaction();
                $stmt = $pdo->prepare("INSERT INTO usuarios (dni, nombres, apellidos, email, telefono, password, categoria, rol, activo, created_at) VALUES (?, ?, ?, ?, ?, ?, ?, 'USUARIO', 1, CURDATE())");
                $stmt->execute([$dni, $nom, $ape, $email, $tel, $hashedPass, $cat]);

                $stmtP = $pdo->prepare("INSERT INTO progreso_etapas (dni_usuario, etapa, estado) VALUES (?, ?, ?)");
                $stmtP->execute([$dni, 1, 'EN_PROCESO']);
                $stmtP->execute([$dni, 2, 'PENDIENTE']);
                $stmtP->execute([$dni, 3, 'PENDIENTE']);
                $stmtP->execute([$dni, 4, 'PENDIENTE']);
                $pdo->commit();

                $_SESSION['user_dni'] = $dni;
                $_SESSION['user_rol'] = 'USUARIO';

                http_response_code(201);
                echo json_encode(["ok" => true, "dni" => $dni, "data" => getFullState($pdo)]);

            } elseif ($resource === 'citas') {
                requireAuth();
                $stmt = $pdo->prepare("INSERT INTO citas (dni_usuario, etapa, lugar, clinica_id, fecha, hora, estado) VALUES (?, ?, ?, ?, ?, ?, 'AGENDADA')");
                $stmt->execute([
                    $input['dni'],
                    $input['stage'],
                    $input['place'],
                    $input['clinicId'] ?: null,
                    $input['date'],
                    $input['time']
                ]);
                http_response_code(201);
                echo json_encode(["ok" => true, "data" => getFullState($pdo)]);
            } else {
                http_response_code(404);
                echo json_encode(["ok" => false, "error" => "Recurso POST no encontrado"]);
            }
            break;

        // -------------------- PUT (Actualización) --------------------
        case 'PUT':
            requireAuth();
            if ($resource === 'citas' && $id) {
                if (($input['actionType'] ?? '') === 'reprogram') {
                    $stmt = $pdo->prepare("UPDATE citas SET fecha = ?, hora = ?, clinica_id = ?, lugar = ?, estado = 'REPROGRAMADA' WHERE id = ? AND etapa = 1");
                    $stmt->execute([$input['date'], $input['time'], $input['clinicId'], $input['place'], $id]);
                } else {
                    $stmt = $pdo->prepare("UPDATE citas SET estado = ? WHERE id = ?");
                    $stmt->execute([$input['status'], $id]);
                }
                echo json_encode(["ok" => true, "data" => getFullState($pdo)]);

            } elseif ($resource === 'usuarios' && $id) {
                $type = $input['actionType'] ?? 'profile';
                if ($type === 'profile') {
                    $stmt = $pdo->prepare("UPDATE usuarios SET nombres = ?, apellidos = ?, telefono = ?, email = ? WHERE dni = ?");
                    $stmt->execute([$input['nom'], $input['ape'], $input['tel'], $input['email'], $id]);
                } elseif ($type === 'toggle_active') {
                    requireAdmin();
                    $stmt = $pdo->prepare("UPDATE usuarios SET activo = NOT activo WHERE dni = ?");
                    $stmt->execute([$id]);
                } elseif ($type === 'toggle_role') {
                    requireAdmin();
                    $stmt = $pdo->prepare("UPDATE usuarios SET rol = IF(rol = 'ADMINISTRADOR', 'USUARIO', 'ADMINISTRADOR') WHERE dni = ?");
                    $stmt->execute([$id]);
                }
                echo json_encode(["ok" => true, "data" => getFullState($pdo)]);

            } elseif ($resource === 'resultados') {
                requireAdmin();
                $dni    = $input['dni'];
                $stage  = (int)$input['stage'];
                $status = $input['status'];
                $obs    = $status === 'OBSERVADO' ? ($input['obs'] ?: 'Sin observación detallada registrada.') : null;

                $pdo->beginTransaction();
                $stmt = $pdo->prepare("UPDATE progreso_etapas SET estado = ?, resultado = ?, observacion = ?, fecha_evaluacion = CURDATE() WHERE dni_usuario = ? AND etapa = ?");
                $stmt->execute([$status, $status, $obs, $dni, $stage]);

                if ($status === 'APROBADO' && $stage < 4) {
                    $nextStage = $stage + 1;
                    $pdo->prepare("UPDATE progreso_etapas SET estado = 'EN_PROCESO' WHERE dni_usuario = ? AND etapa = ? AND estado = 'PENDIENTE'")->execute([$dni, $nextStage]);
                }

                $pdo->prepare("UPDATE citas SET estado = 'ASISTIO' WHERE dni_usuario = ? AND etapa = ? AND estado IN ('AGENDADA', 'CONFIRMADA', 'REPROGRAMADA')")->execute([$dni, $stage]);
                $pdo->commit();

                echo json_encode(["ok" => true, "data" => getFullState($pdo)]);
            } else {
                http_response_code(400);
                echo json_encode(["ok" => false, "error" => "Solicitud PUT inválida"]);
            }
            break;

        // -------------------- DELETE (Eliminación / Cancelación) --------------------
        case 'DELETE':
            requireAuth();
            if ($resource === 'citas' && $id) {
                // Si se envía ?hard=1 elimina físicamente el registro; si no, marca CANCELADA
                if (($_GET['hard'] ?? '') === '1') {
                    requireAdmin();
                    $stmt = $pdo->prepare("DELETE FROM citas WHERE id = ?");
                    $stmt->execute([$id]);
                } else {
                    $stmt = $pdo->prepare("UPDATE citas SET estado = 'CANCELADA' WHERE id = ?");
                    $stmt->execute([$id]);
                }
                echo json_encode(["ok" => true, "data" => getFullState($pdo)]);
            } else {
                http_response_code(400);
                echo json_encode(["ok" => false, "error" => "Solicitud DELETE inválida"]);
            }
            break;

        default:
            http_response_code(405);
            echo json_encode(["ok" => false, "error" => "Método HTTP no permitido"]);
    }
} catch (Exception $e) {
    if ($pdo->inTransaction()) $pdo->rollBack();
    http_response_code(500);
    echo json_encode(["ok" => false, "error" => $e->getMessage()]);
}