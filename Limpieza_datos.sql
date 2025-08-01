-- Conectando a base de datos

USE paigo;
SET SQL_SAFE_UPDATES = 0;

-- LIMPIEZA DE DATOS DE LA TABLA SOLICITUDES 

DELIMITER //
CREATE PROCEDURE limp()
BEGIN
    SELECT * FROM solicitudes;
END //
DELIMITER ;

CALL limp();

-- Deteccion de valores duplicados en solicitudes
SELECT count(*) AS Cantidad_duplicados FROM (
SELECT id_solicitud, count(*) FROM solicitudes GROUP BY id_solicitud HAVING count(*) > 1
) AS subquery; -- Tenemos 0 valores duplicados


-- Corregir nombres y tipo de datos de la tabla solicitudes.

ALTER TABLE solicitudes CHANGE COLUMN  `Codigo solicitud` id_solicitud varchar(250) not null;
ALTER TABLE solicitudes CHANGE COLUMN `Cedula` cedula INT not null;
ALTER TABLE solicitudes CHANGE COLUMN `Fecha solicitud` fecha_solicitud TEXT;
ALTER TABLE solicitudes CHANGE COLUMN `Estado solicitud` estado_solicitud VARCHAR(50);
ALTER TABLE solicitudes CHANGE COLUMN `Canal` canal VARCHAR(50);

-- Correccion de formato fecha en la columna fecha_solicitud
UPDATE solicitudes
SET fecha_solicitud = CASE
    WHEN fecha_solicitud LIKE '%/%' THEN STR_TO_DATE(fecha_solicitud, '%m/%d/%Y')
    WHEN fecha_solicitud LIKE '%-%' THEN STR_TO_DATE(fecha_solicitud, '%Y-%m-%d')
    ELSE NULL
END
WHERE fecha_solicitud IS NOT NULL;
 
 -- Correccion de tipo de dato en la columna monto_solicitado
 
UPDATE solicitudes 
	SET `Monto solicitado` = NULL 
	WHERE `Monto solicitado` = '' OR `Monto solicitado` = 0;
    
ALTER TABLE solicitudes CHANGE COLUMN `Monto solicitado` monto_solicitado INT NULL;

-- Aplicacion de Primary Key en la tabla Solicitudes.

ALTER TABLE solicitudes ADD PRIMARY KEY(id_solicitud);

-- Aplicacion de Foreign Key
ALTER TABLE solicitudes  ADD CONSTRAINT fk_solicitudes_atributos FOREIGN KEY (cedula) REFERENCES atributos_clientes(cedula);

-- LIMPIEZA DE DATOS DE LA TABLA PRESTAMOS

DELIMITER //
CREATE PROCEDURE limp1()
BEGIN
    SELECT * FROM prestamos;
END //
DELIMITER ;

CALL limp1();
SELECT COUNT(*) FROM prestamos;

-- Deteccion de valores duplicados en solicitudes
SELECT count(*) AS Cantidad_duplicados FROM (
SELECT id_prestamos, count(*) FROM prestamos GROUP BY id_prestamos HAVING count(*) > 1
) AS subquery; -- Tenemos 0 valores duplicados

-- Corregir nombres y tipo de datos de la tabla prestamos

ALTER TABLE prestamos CHANGE COLUMN `Codigo prestamo` id_prestamos VARCHAR(250) NOT NULL PRIMARY KEY;
ALTER TABLE prestamos CHANGE COLUMN `Cedula` cedula INT NOT NULL;
ALTER TABLE prestamos CHANGE COLUMN `Codigo solicitud` id_solicitud VARCHAR(250) NOT NULL;

-- Correcion de fecha de la columna fecha otorgamiento

UPDATE prestamos
SET `Fecha otorgamiento` = CASE
    WHEN `Fecha otorgamiento` LIKE '%/%' THEN STR_TO_DATE(`Fecha otorgamiento`, '%m/%d/%Y')
    WHEN `Fecha otorgamiento` LIKE '%-%' THEN STR_TO_DATE(`Fecha otorgamiento`, '%Y-%m-%d')
    ELSE NULL
END
WHERE `Fecha otorgamiento` IS NOT NULL;

--

ALTER TABLE prestamos CHANGE COLUMN `Fecha otorgamiento` fecha_otorgamientos DATE;
ALTER TABLE prestamos CHANGE COLUMN  `Monto` monto INT;
ALTER TABLE prestamos CHANGE COLUMN `Valor Cuota` valor_cuota NUMERIC(15, 8);
ALTER TABLE prestamos CHANGE COLUMN `Cantidad de cuotas` cantidad_cuotas INT;
ALTER TABLE prestamos CHANGE COLUMN `Tasa` tasa NUMERIC(10, 2);
UPDATE prestamos SET tasa = tasa / 100;

-- 
UPDATE prestamos
SET `Primer vencimiento` = CASE
    WHEN `Primer vencimiento` LIKE '%/%' THEN STR_TO_DATE(`Primer vencimiento`, '%m/%d/%Y %H:%i:%s')
    WHEN `Primer vencimiento` LIKE '%-%' THEN STR_TO_DATE(`Primer vencimiento`, '%Y-%m-%d %H:%i:%s')
    ELSE NULL
END
WHERE `Primer vencimiento` IS NOT NULL;

alter table prestamos CHANGE COLUMN `Primer vencimiento` primer_vencimiento DATETIME;
ALTER TABLE prestamos CHANGE COLUMN `primer_vencimiento` primer_vencimiento DATE;

-- Asignacion de clave foranea
ALTER TABLE prestamos ADD CONSTRAINT fk_prestamos FOREIGN KEY(id_solicitud) REFERENCES solicitudes(id_solicitud);
ALTER TABLE prestamos ADD CONSTRAINT fk_prestamos_atributos FOREIGN KEY (cedula) REFERENCES atributos_clientes(cedula);

-- LIMPIEZA DE DATOS DE LA TABLA ATRIBUTOS_CLIENTES

DELIMITER //
CREATE PROCEDURE limp2()
BEGIN
    SELECT * FROM atributos_clientes;
END //
DELIMITER ;

CALL limp2();

-- Corregir nombres y tipo de datos de la tabla atributos_clientes

ALTER TABLE atributos_clientes CHANGE COLUMN `Cedula` cedula INT PRIMARY KEY NOT NULL;
ALTER TABLE atributos_clientes CHANGE COLUMN `Nombre` nombre VARCHAR(50) NOT NULL;

-- Correcion de fecha de la columna fecha de nacimiento

UPDATE atributos_clientes
SET `Fecha de nacimiento` = CASE
    WHEN `Fecha de nacimiento` LIKE '%/%' THEN STR_TO_DATE(`Fecha de nacimiento`, '%m/%d/%Y')
    WHEN `Fecha de nacimiento` LIKE '%-%' THEN STR_TO_DATE(`Fecha de nacimiento`, '%Y-%m-%d')
    ELSE NULL
END
WHERE `Fecha de nacimiento` IS NOT NULL;

ALTER TABLE atributos_clientes CHANGE COLUMN `Fecha de nacimiento` fecha_nacimiento DATE;
ALTER TABLE atributos_clientes CHANGE COLUMN `Genero` genero VARCHAR(50);
ALTER TABLE atributos_clientes CHANGE COLUMN `Zona Geografica` zona_geografica VARCHAR(10);
ALTER TABLE atributos_clientes CHANGE COLUMN `Clasificacion RiskCentral` clasificacion_riskcentral INT;
ALTER TABLE atributos_clientes CHANGE COLUMN `Email` email VARCHAR(200);
