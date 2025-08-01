-- ================================================
--         CONSULTAS A LA BAS DE DATOS
-- ================================================

-- 1. CONSULTAS BASICAS DE VERIFICACION
-- ---------------------------------------
SELECT COUNT(*) FROM prestamos;
SELECT COUNT(*) FROM solicitudes;
SELECT COUNT(*) FROM atributos_clientes;

-- 2. CONSULTAS DE ANALISIS PRINCIPAL
-- --------------------------------------
-- Tasa de aprobación por canal
SELECT canal,COUNT(*) AS total_solicitudes,
SUM(CASE WHEN estado_solicitud = 'Approved' THEN 1 ELSE 0 END) AS aprobada,
ROUND((SUM(CASE WHEN estado_solicitud = 'Approved' THEN 1 ELSE 0 END) / COUNT(*)) * 100, 2) AS tasa_aprobacion FROM solicitudes 
GROUP BY canal ORDER BY total_solicitudes DESC;
-- El canal con mas tasa de aprobacion es via Web con un 59.8 de tasa de aprobacion con 1700 prestamos aprobados.

-- Monto promedio de prestamo por genero
SELECT genero, ROUND(AVG(monto) ,2) AS Monto_promedio FROM prestamos 
JOIN atributos_clientes ON prestamos.cedula = atributos_clientes.cedula 
GROUP BY Genero;
-- Realmente no hay una diferencia signficativa, aunque los hombres tienen a obtener un poco mas realmente la diferencia es insignificante.

-- Monto promedio solicitado segun su calificacion de riesgo
SELECT 
	CASE 
	WHEN clasificacion_riskcentral = 1 THEN 'Muy bajo'
	WHEN clasificacion_riskcentral = 2 THEN 'Bajo'
	WHEN clasificacion_riskcentral = 3 THEN 'Moderadamente bajo'
	WHEN clasificacion_riskcentral = 4 THEN 'Medio'
	WHEN clasificacion_riskcentral = 5 THEN 'Moderadamente alto'
	WHEN clasificacion_riskcentral = 6 THEN 'Alto'
	WHEN clasificacion_riskcentral = 7 THEN 'Muy alto'
	END AS Clasificacion_de_riesgo, 
	ROUND(AVG(monto_solicitado), 2) AS Monto_promedio_solicitado 
	FROM solicitudes 
	JOIN atributos_clientes ON solicitudes.cedula = atributos_clientes.cedula 
	GROUP BY clasificacion_riskcentral 
	ORDER BY  Monto_promedio_solicitado;
    -- Podemos observar una diferencia significativa ent
    select * from prestamos;
    -- Tasa promedio segun su calificacion de riesgo
    SELECT 
	CASE 
	WHEN clasificacion_riskcentral = 1 THEN 'Muy bajo'
	WHEN clasificacion_riskcentral = 2 THEN 'Bajo'
	WHEN clasificacion_riskcentral = 3 THEN 'Moderadamente bajo'
	WHEN clasificacion_riskcentral = 4 THEN 'Medio'
	WHEN clasificacion_riskcentral = 5 THEN 'Moderadamente alto'
	WHEN clasificacion_riskcentral = 6 THEN 'Alto'
	WHEN clasificacion_riskcentral = 7 THEN 'Muy alto'
	END AS Clasificacion_de_riesgo, 
	ROUND(AVG(tasa), 2) AS tasa_promedio 
	FROM atributos_clientes JOIN prestamos ON atributos_clientes.cedula = prestamos.cedula
	GROUP BY clasificacion_riskcentral ORDER BY tasa_promedio ASC;
    -- Podemos encontrar una innconcordancia ya que los clientes con calificacion de riesgo bajo tienen una tasa promedio de 1.05 y los de muy bajo 1.07 cuando
    --  tendria que ser al reves
    
    SELECT  * from atributos_clientes JOIN prestamos ON atributos_clientes.cedula = prestamos.cedula where clasificacion_riskcentral = 6 
    or clasificacion_riskcentral = 7;  -- No hay ninguna persona con clasificacion 6-7 de riesgo que haya sacado un prestamo
    
    SELECT * from atributos_clientes where clasificacion_riskcentral = 6 OR clasificacion_riskcentral = 7;
    
    
    -- Que edad tiene la gente que pide los prestamos.
SELECT 
    CASE
        WHEN TIMESTAMPDIFF(YEAR, fecha_nacimiento, CURDATE()) BETWEEN 18 AND 24 THEN '18-24'
        WHEN TIMESTAMPDIFF(YEAR, fecha_nacimiento, CURDATE()) BETWEEN 25 AND 34 THEN '25-34'
        WHEN TIMESTAMPDIFF(YEAR, fecha_nacimiento, CURDATE()) BETWEEN 35 AND 44 THEN '35-44'
        WHEN TIMESTAMPDIFF(YEAR, fecha_nacimiento, CURDATE()) BETWEEN 45 AND 54 THEN '45-54'
        WHEN TIMESTAMPDIFF(YEAR, fecha_nacimiento, CURDATE()) BETWEEN 55 AND 64 THEN '55-64'
        WHEN TIMESTAMPDIFF(YEAR, fecha_nacimiento, CURDATE()) >= 65 THEN '65+'
        ELSE 'Menor de 18'
    END AS rango_edad,
    COUNT(*) AS cantidad_clientes,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM atributos_clientes), 2) AS porcentaje
FROM atributos_clientes
GROUP BY rango_edad
ORDER BY rango_edad;
    
    
-- Siguiendo la consulta anterior, ahora tambien agrupados por genero
SELECT 
    CASE
        WHEN TIMESTAMPDIFF(YEAR, fecha_nacimiento, CURDATE()) BETWEEN 18 AND 24 THEN '18-24'
        WHEN TIMESTAMPDIFF(YEAR, fecha_nacimiento, CURDATE()) BETWEEN 25 AND 34 THEN '25-34'
        WHEN TIMESTAMPDIFF(YEAR, fecha_nacimiento, CURDATE()) BETWEEN 35 AND 44 THEN '35-44'
        WHEN TIMESTAMPDIFF(YEAR, fecha_nacimiento, CURDATE()) BETWEEN 45 AND 54 THEN '45-54'
        WHEN TIMESTAMPDIFF(YEAR, fecha_nacimiento, CURDATE()) BETWEEN 55 AND 64 THEN '55-64'
        WHEN TIMESTAMPDIFF(YEAR, fecha_nacimiento, CURDATE()) >= 65 THEN '65+'
        ELSE 'Menor de 18'
    END AS rango_edad,
    genero,
    COUNT(*) AS cantidad_clientes
FROM atributos_clientes
GROUP BY rango_edad, genero
ORDER BY rango_edad, genero;

