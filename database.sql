-- phpMyAdmin SQL Dump
-- version 5.2.3
-- https://www.phpmyadmin.net/
--
-- Servidor: 127.0.0.1
-- Tiempo de generación: 08-12-2026 a las 17:35:32
-- Versión del servidor: 10.11.19-MariaDB
-- Versión de PHP: 8.5.13

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Base de datos: `brevetelisto_db`
--

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `citas`
--

CREATE TABLE `citas` (
  `id` int(11) NOT NULL,
  `dni_usuario` varchar(8) NOT NULL,
  `etapa` tinyint(4) NOT NULL,
  `lugar` varchar(150) NOT NULL,
  `clinica_id` int(11) DEFAULT NULL,
  `fecha` date NOT NULL,
  `hora` time NOT NULL,
  `estado` enum('AGENDADA','CONFIRMADA','REPROGRAMADA','ASISTIO','CANCELADA') NOT NULL DEFAULT 'AGENDADA'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `citas`
--

INSERT INTO `citas` (`id`, `dni_usuario`, `etapa`, `lugar`, `clinica_id`, `fecha`, `hora`, `estado`) VALUES
(101, '71234567', 2, 'Sede MML · Av. Escardó (San Miguel)', NULL, '2026-12-07', '09:30:00', 'CONFIRMADA'),
(102, '74567890', 1, 'Centro Médico Vía Salud', 1, '2026-12-07', '11:00:00', 'AGENDADA'),
(103, '72345678', 1, 'Clínica Ocupacional San Borja', 3, '2026-06-15', '08:30:00', 'AGENDADA'),
(104, '76789012', 3, 'Circuito MML · San Miguel', NULL, '2026-06-16', '10:00:00', 'CONFIRMADA'),
(105, '71234567', 1, 'Centro Médico Ruta Segura', 4, '2026-05-27', '08:00:00', 'ASISTIO'),
(106, '77100013', 2, 'Sede MML · Av. Escardó (San Miguel)', NULL, '2026-12-07', '10:30:00', 'AGENDADA'),
(107, '77100015', 3, 'Circuito MML · San Miguel', NULL, '2026-12-07', '14:00:00', 'CONFIRMADA'),
(108, '77100011', 1, 'Medicentro Pacífico', 10, '2026-06-14', '09:00:00', 'AGENDADA'),
(109, '77100017', 4, 'Sede MML · Av. Escardó (San Miguel)', NULL, '2026-06-15', '11:30:00', 'CONFIRMADA'),
(110, '77100019', 2, 'Sede MML · Av. Escardó (San Miguel)', NULL, '2026-12-07', '12:00:00', 'AGENDADA');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `clinicas`
--

CREATE TABLE `clinicas` (
  `id` int(11) NOT NULL,
  `nombre` varchar(120) NOT NULL,
  `distrito` varchar(80) NOT NULL,
  `direccion` varchar(150) NOT NULL,
  `telefono` varchar(25) NOT NULL,
  `horario` varchar(80) NOT NULL,
  `precio` decimal(6,2) NOT NULL,
  `rating` decimal(2,1) NOT NULL,
  `latitud` decimal(10,7) DEFAULT NULL,
  `longitud` decimal(10,7) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `clinicas`
--

INSERT INTO `clinicas` (`id`, `nombre`, `distrito`, `direccion`, `telefono`, `horario`, `precio`, `rating`, `latitud`, `longitud`) VALUES
(1, 'Centro Médico Vía Salud', 'Cercado de Lima', 'Av. Alfonso Ugarte 1234', '(01) 423-5510', 'Lun–Sáb 7:00–18:00', 80.00, 4.6, -12.0549970, -77.0422390),
(2, 'Policlínico Brevet Express', 'Surquillo', 'Av. Angamos Este 980', '(01) 271-4422', 'Lun–Sáb 8:00–19:00', 75.00, 4.4, -12.1132840, -77.0214100),
(3, 'Clínica Ocupacional San Borja', 'San Borja', 'Av. San Luis 2455', '(01) 346-7788', 'Lun–Vie 8:00–17:00', 90.00, 4.7, -12.0980030, -76.9947970),
(4, 'Centro Médico Ruta Segura', 'Lince', 'Av. Arenales 1560', '(01) 472-3390', 'Lun–Sáb 7:30–18:30', 78.00, 4.3, -12.0804550, -77.0364430),
(5, 'Medicentro Conductor Seguro', 'Los Olivos', 'Av. Universitaria 6200', '(01) 528-1190', 'Lun–Sáb 8:00–18:00', 70.00, 4.2, -11.9634540, -77.0705850),
(6, 'Clínica de Aptitud Lima Norte', 'Independencia', 'Av. Túpac Amaru 3100', '(01) 558-6633', 'Lun–Sáb 7:00–17:00', 72.00, 4.1, -11.9402260, -77.0501680),
(7, 'Policlínico Salud al Volante', 'Ate', 'Carretera Central 1850', '(01) 351-2244', 'Lun–Sáb 8:00–19:00', 68.00, 4.0, -12.0200420, -76.9025390),
(8, 'Centro Médico Integral Miraflores', 'Miraflores', 'Av. Benavides 740', '(01) 445-9012', 'Lun–Vie 8:00–18:00', 95.00, 4.8, -12.1251510, -77.0253440),
(9, 'Clínica Ocupacional San Juan', 'San Juan de Lurigancho', 'Av. Próceres de la Ind. 4500', '(01) 387-5566', 'Lun–Sáb 7:30–18:00', 70.00, 4.2, -11.9570730, -76.9853090),
(10, 'Medicentro Pacífico', 'Pueblo Libre', 'Av. La Marina 985', '(01) 461-7723', 'Lun–Sáb 8:00–18:00', 76.00, 4.5, -12.0812830, -77.0722060),
(11, 'Centro Médico Vía Libre', 'Villa El Salvador', 'Av. Revolución 2200', '(01) 293-4040', 'Lun–Sáb 8:00–17:30', 65.00, 4.0, -12.2118000, -76.9375710),
(12, 'Clínica del Conductor Surco', 'Santiago de Surco', 'Av. Caminos del Inca 1820', '(01) 448-3311', 'Lun–Vie 8:00–18:00', 88.00, 4.6, -12.1281780, -76.9816360);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `progreso_etapas`
--

CREATE TABLE `progreso_etapas` (
  `id` int(11) NOT NULL,
  `dni_usuario` varchar(8) NOT NULL,
  `etapa` tinyint(4) NOT NULL,
  `estado` enum('PENDIENTE','EN_PROCESO','APROBADO','OBSERVADO') NOT NULL DEFAULT 'PENDIENTE',
  `resultado` enum('APROBADO','OBSERVADO') DEFAULT NULL,
  `observacion` text DEFAULT NULL,
  `fecha_evaluacion` date DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `progreso_etapas`
--

INSERT INTO `progreso_etapas` (`id`, `dni_usuario`, `etapa`, `estado`, `resultado`, `observacion`, `fecha_evaluacion`) VALUES
(1, '70000001', 1, 'APROBADO', 'APROBADO', NULL, NULL),
(2, '70000001', 2, 'APROBADO', 'APROBADO', NULL, NULL),
(3, '70000001', 3, 'APROBADO', 'APROBADO', NULL, NULL),
(4, '70000001', 4, 'APROBADO', 'APROBADO', NULL, NULL),
(5, '71234567', 1, 'APROBADO', 'APROBADO', NULL, '2026-05-28'),
(6, '71234567', 2, 'EN_PROCESO', NULL, NULL, NULL),
(7, '71234567', 3, 'PENDIENTE', NULL, NULL, NULL),
(8, '71234567', 4, 'PENDIENTE', NULL, NULL, NULL),
(9, '72345678', 1, 'OBSERVADO', 'OBSERVADO', 'Agudeza visual por debajo del mínimo en ojo izquierdo. Debe presentarse con corrección óptica (lentes) y repetir el examen.', '2026-06-02'),
(10, '72345678', 2, 'PENDIENTE', NULL, NULL, NULL),
(11, '72345678', 3, 'PENDIENTE', NULL, NULL, NULL),
(12, '72345678', 4, 'PENDIENTE', NULL, NULL, NULL),
(13, '73456789', 1, 'APROBADO', 'APROBADO', NULL, '2026-03-20'),
(14, '73456789', 2, 'APROBADO', 'APROBADO', NULL, '2026-04-02'),
(15, '73456789', 3, 'APROBADO', 'APROBADO', NULL, '2026-04-18'),
(16, '73456789', 4, 'APROBADO', 'APROBADO', NULL, '2026-04-25'),
(17, '74567890', 1, 'EN_PROCESO', NULL, NULL, NULL),
(18, '74567890', 2, 'PENDIENTE', NULL, NULL, NULL),
(19, '74567890', 3, 'PENDIENTE', NULL, NULL, NULL),
(20, '74567890', 4, 'PENDIENTE', NULL, NULL, NULL),
(21, '75678901', 1, 'APROBADO', 'APROBADO', NULL, '2026-05-05'),
(22, '75678901', 2, 'OBSERVADO', 'OBSERVADO', 'No alcanzó el puntaje mínimo (40/50). Debe reprogramar la prueba escrita.', '2026-05-12'),
(23, '75678901', 3, 'PENDIENTE', NULL, NULL, NULL),
(24, '75678901', 4, 'PENDIENTE', NULL, NULL, NULL),
(25, '76789012', 1, 'APROBADO', 'APROBADO', NULL, '2026-06-04'),
(26, '76789012', 2, 'APROBADO', 'APROBADO', NULL, '2026-06-09'),
(27, '76789012', 3, 'EN_PROCESO', NULL, NULL, NULL),
(28, '76789012', 4, 'PENDIENTE', NULL, NULL, NULL),
(29, '77100011', 1, 'EN_PROCESO', NULL, NULL, NULL),
(30, '77100011', 2, 'PENDIENTE', NULL, NULL, NULL),
(31, '77100011', 3, 'PENDIENTE', NULL, NULL, NULL),
(32, '77100011', 4, 'PENDIENTE', NULL, NULL, NULL),
(33, '77100012', 1, 'OBSERVADO', 'OBSERVADO', 'Agudeza visual insuficiente sin corrección. Debe repetir el examen usando lentes.', '2026-06-10'),
(34, '77100012', 2, 'PENDIENTE', NULL, NULL, NULL),
(35, '77100012', 3, 'PENDIENTE', NULL, NULL, NULL),
(36, '77100012', 4, 'PENDIENTE', NULL, NULL, NULL),
(37, '77100013', 1, 'APROBADO', 'APROBADO', 'Aprobado tras subsanar observación de visión con corrección óptica.', '2026-05-30'),
(38, '77100013', 2, 'EN_PROCESO', NULL, NULL, NULL),
(39, '77100013', 3, 'PENDIENTE', NULL, NULL, NULL),
(40, '77100013', 4, 'PENDIENTE', NULL, NULL, NULL),
(41, '77100014', 1, 'APROBADO', 'APROBADO', NULL, '2026-05-29'),
(42, '77100014', 2, 'OBSERVADO', 'OBSERVADO', 'Puntaje 38/50, por debajo del mínimo (43/50). Debe reprogramar la prueba escrita.', '2026-06-08'),
(43, '77100014', 3, 'PENDIENTE', NULL, NULL, NULL),
(44, '77100014', 4, 'PENDIENTE', NULL, NULL, NULL),
(45, '77100015', 1, 'APROBADO', 'APROBADO', NULL, '2026-05-22'),
(46, '77100015', 2, 'APROBADO', 'APROBADO', NULL, '2026-05-31'),
(47, '77100015', 3, 'EN_PROCESO', NULL, NULL, NULL),
(48, '77100015', 4, 'PENDIENTE', NULL, NULL, NULL),
(49, '77100016', 1, 'APROBADO', 'APROBADO', NULL, '2026-05-19'),
(50, '77100016', 2, 'APROBADO', 'APROBADO', NULL, '2026-05-28'),
(51, '77100016', 3, 'OBSERVADO', 'OBSERVADO', 'No respetó la señal de PARE y falló el estacionamiento en retroceso. Debe repetir la prueba de manejo.', '2026-06-09'),
(52, '77100016', 4, 'PENDIENTE', NULL, NULL, NULL),
(53, '77100017', 1, 'APROBADO', 'APROBADO', NULL, '2026-04-25'),
(54, '77100017', 2, 'APROBADO', 'APROBADO', NULL, '2026-05-05'),
(55, '77100017', 3, 'APROBADO', 'APROBADO', NULL, '2026-05-20'),
(56, '77100017', 4, 'EN_PROCESO', NULL, NULL, NULL),
(57, '77100018', 1, 'APROBADO', 'APROBADO', NULL, '2026-03-14'),
(58, '77100018', 2, 'APROBADO', 'APROBADO', NULL, '2026-03-25'),
(59, '77100018', 3, 'APROBADO', 'APROBADO', NULL, '2026-04-10'),
(60, '77100018', 4, 'APROBADO', 'APROBADO', NULL, '2026-04-17'),
(61, '77100019', 1, 'APROBADO', 'APROBADO', 'Observación inicial por audición leve; subsanada y aprobado en la segunda evaluación.', '2026-05-26'),
(62, '77100019', 2, 'EN_PROCESO', NULL, NULL, NULL),
(63, '77100019', 3, 'PENDIENTE', NULL, NULL, NULL),
(64, '77100019', 4, 'PENDIENTE', NULL, NULL, NULL),
(65, '77100020', 1, 'APROBADO', 'APROBADO', NULL, '2026-05-06'),
(66, '77100020', 2, 'APROBADO', 'APROBADO', NULL, '2026-05-16'),
(67, '77100020', 3, 'OBSERVADO', 'OBSERVADO', 'Segunda observación: velocidad excesiva en circuito y mal uso de espejos. Requiere más práctica antes de reprogramar.', '2026-06-05'),
(68, '77100020', 4, 'PENDIENTE', NULL, NULL, NULL),
(69, '77100021', 1, 'OBSERVADO', 'OBSERVADO', 'Capacidad auditiva por debajo del umbral requerido. Derivado a evaluación especializada.', '2026-05-03'),
(70, '77100021', 2, 'PENDIENTE', NULL, NULL, NULL),
(71, '77100021', 3, 'PENDIENTE', NULL, NULL, NULL),
(72, '77100021', 4, 'PENDIENTE', NULL, NULL, NULL),
(73, '77100022', 1, 'APROBADO', 'APROBADO', NULL, '2026-04-16'),
(74, '77100022', 2, 'APROBADO', 'APROBADO', 'Aprobada en el segundo intento tras observación previa por puntaje insuficiente.', '2026-04-28'),
(75, '77100022', 3, 'APROBADO', 'APROBADO', NULL, '2026-05-14'),
(76, '77100022', 4, 'EN_PROCESO', NULL, NULL, NULL),
(77, '12345678', 1, 'EN_PROCESO', NULL, NULL, NULL),
(78, '12345678', 2, 'PENDIENTE', NULL, NULL, NULL),
(79, '12345678', 3, 'PENDIENTE', NULL, NULL, NULL),
(80, '12345678', 4, 'PENDIENTE', NULL, NULL, NULL);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `usuarios`
--

CREATE TABLE `usuarios` (
  `dni` varchar(8) NOT NULL,
  `nombres` varchar(100) NOT NULL,
  `apellidos` varchar(100) NOT NULL,
  `email` varchar(120) NOT NULL,
  `telefono` varchar(15) DEFAULT NULL,
  `password` varchar(255) NOT NULL,
  `categoria` enum('A-I','A-IIa','A-IIIa','B-IIc') NOT NULL DEFAULT 'A-I',
  `rol` enum('USUARIO','ADMINISTRADOR') NOT NULL DEFAULT 'USUARIO',
  `activo` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` date NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `usuarios`
--

INSERT INTO `usuarios` (`dni`, `nombres`, `apellidos`, `email`, `telefono`, `password`, `categoria`, `rol`, `activo`, `created_at`) VALUES
('12345678', 'ANGELO', 'SANCHEZ FLORES', 'angelo12345678@gmail.com', '943692520', '123456', 'A-I', 'USUARIO', 1, '2026-12-07'),
('70000001', 'Lucía', 'Ramírez', 'admin@brevetelisto.pe', '999111222', 'admin123', 'A-I', 'ADMINISTRADOR', 1, '2025-01-10'),
('71234567', 'Carlos', 'Quispe', 'carlos.q@gmail.com', '987654321', '$2y$12$Yhe3zKa6k/39/xgY0zEc4.OV6J4gyRCtlsVtI50VHVyiUpIBKeq4O', 'A-I', 'USUARIO', 1, '2026-05-20'),
('72345678', 'María', 'Flores', 'maria.f@gmail.com', '955667788', 'maria123', 'A-IIa', 'USUARIO', 1, '2026-05-22'),
('73456789', 'José', 'Huamán', 'jose.h@gmail.com', '944332211', 'jose123', 'A-I', 'USUARIO', 1, '2026-03-15'),
('74567890', 'Ana', 'Torres', 'ana.t@gmail.com', '933221100', 'ana123', 'B-IIc', 'USUARIO', 1, '2026-06-08'),
('75678901', 'Pedro', 'Castillo', 'pedro.c@gmail.com', '922110099', 'pedro123', 'A-I', 'USUARIO', 0, '2026-04-30'),
('76789012', 'Rosa', 'Mendoza', 'rosa.m@gmail.com', '911009988', 'rosa123', 'A-IIa', 'USUARIO', 1, '2026-06-01'),
('77100011', 'Juan', 'Mamani', 'juan.m@gmail.com', '987100011', 'juan123', 'A-I', 'USUARIO', 1, '2026-06-09'),
('77100012', 'Lucía', 'Vargas', 'lucia.v@gmail.com', '987100012', 'lucia123', 'A-IIa', 'USUARIO', 1, '2026-06-07'),
('77100013', 'Diego', 'Rojas', 'diego.r@gmail.com', '987100013', 'diego123', 'A-I', 'USUARIO', 1, '2026-05-25'),
('77100014', 'Carmen', 'Salazar', 'carmen.s@gmail.com', '987100014', 'carmen123', 'A-I', 'USUARIO', 1, '2026-05-24'),
('77100015', 'Miguel', 'Paredes', 'miguel.p@gmail.com', '987100015', 'miguel123', 'A-IIIa', 'USUARIO', 1, '2026-05-18'),
('77100016', 'Sofía', 'Chávez', 'sofia.c@gmail.com', '987100016', 'sofia123', 'B-IIc', 'USUARIO', 1, '2026-05-15'),
('77100017', 'Andrés', 'Cárdenas', 'andres.c@gmail.com', '987100017', 'andres123', 'A-I', 'USUARIO', 1, '2026-04-20'),
('77100018', 'Valeria', 'Núñez', 'valeria.n@gmail.com', '987100018', 'valeria123', 'A-I', 'USUARIO', 1, '2026-03-10'),
('77100019', 'Renzo', 'Aguilar', 'renzo.a@gmail.com', '987100019', 'renzo123', 'A-IIa', 'USUARIO', 1, '2026-05-21'),
('77100020', 'Patricia', 'León', 'patricia.l@gmail.com', '987100020', 'patri123', 'A-I', 'USUARIO', 1, '2026-05-02'),
('77100021', 'Gabriel', 'Espinoza', 'gabriel.e@gmail.com', '987100021', 'gabriel123', 'A-IIIa', 'USUARIO', 0, '2026-04-28'),
('77100022', 'Daniela', 'Ríos', 'daniela.r@gmail.com', '987100022', 'daniela123', 'A-I', 'USUARIO', 1, '2026-04-12');

--
-- Índices para tablas volcadas
--

--
-- Indices de la tabla `citas`
--
ALTER TABLE `citas`
  ADD PRIMARY KEY (`id`),
  ADD KEY `fk_citas_usuario` (`dni_usuario`),
  ADD KEY `fk_citas_clinica` (`clinica_id`);

--
-- Indices de la tabla `clinicas`
--
ALTER TABLE `clinicas`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `progreso_etapas`
--
ALTER TABLE `progreso_etapas`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uk_usuario_etapa` (`dni_usuario`,`etapa`);

--
-- Indices de la tabla `usuarios`
--
ALTER TABLE `usuarios`
  ADD PRIMARY KEY (`dni`),
  ADD UNIQUE KEY `email` (`email`);

--
-- AUTO_INCREMENT de las tablas volcadas
--

--
-- AUTO_INCREMENT de la tabla `citas`
--
ALTER TABLE `citas`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=111;

--
-- AUTO_INCREMENT de la tabla `clinicas`
--
ALTER TABLE `clinicas`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=13;

--
-- AUTO_INCREMENT de la tabla `progreso_etapas`
--
ALTER TABLE `progreso_etapas`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=81;

--
-- Restricciones para tablas volcadas
--

--
-- Filtros para la tabla `citas`
--
ALTER TABLE `citas`
  ADD CONSTRAINT `fk_citas_clinica` FOREIGN KEY (`clinica_id`) REFERENCES `clinicas` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_citas_usuario` FOREIGN KEY (`dni_usuario`) REFERENCES `usuarios` (`dni`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Filtros para la tabla `progreso_etapas`
--
ALTER TABLE `progreso_etapas`
  ADD CONSTRAINT `fk_progreso_usuario` FOREIGN KEY (`dni_usuario`) REFERENCES `usuarios` (`dni`) ON DELETE CASCADE ON UPDATE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
