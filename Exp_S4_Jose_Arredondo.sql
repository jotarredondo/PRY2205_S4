// Caso 1
SELECT INITCAP(t.nombre || ' ' || t.appaterno || ' ' || t.apmaterno) AS "Nombre Completo trabajador",
TO_CHAR(t.numrut, 'FM999G999G999G999') || '-' || t.dvrut AS "RUT Trabajador",
NVL(INITCAP(tt.desc_categoria), 'SIN CATEGORIA') AS "Tipo Trabajador",
NVL(INITCAP(cc.nombre_ciudad), 'SIN CIUDAD') AS "Ciudad Trabajador",
TO_CHAR(t.sueldo_base, '$999G999G990') AS "Sueldo Base"
FROM trabajador t
LEFT JOIN comuna_ciudad cc ON t.id_ciudad = cc.id_ciudad
LEFT JOIN tipo_trabajador tt ON t.id_categoria_t = tt.id_categoria
WHERE t.sueldo_base BETWEEN 650000 AND 3000000
ORDER BY cc.nombre_ciudad DESC,  t.sueldo_base ASC;

// CASO 2
SELECT TO_CHAR(t.numrut, 'FM999G999G999G999') || '-' || t.dvrut AS "RUT Trabajador",
INITCAP(t.nombre) || ' ' || UPPER(t.appaterno) || ' ' AS "Nombre Trabajador",
COUNT(tc.nro_ticket) AS "Total Tickets",
TO_CHAR(SUM(tc.monto_ticket), '$999G999G990') AS "Total Vendido",
TO_CHAR(NVL(SUM(ct.valor_comision), 0), '$999G999G990') AS "Comisión Total",
UPPER(tt.desc_categoria) AS "Tipo Trabajador",
NVL(UPPER(cc.nombre_ciudad), 'SIN CIUDAD') AS "Ciudad Trabajador"
FROM trabajador t
JOIN tipo_trabajador  tt ON t.id_categoria_t = tt.id_categoria
LEFT JOIN comuna_ciudad cc ON t.id_ciudad     = cc.id_ciudad
JOIN tickets_concierto tc ON t.numrut         = tc.numrut_t
LEFT JOIN comisiones_ticket ct ON tc.nro_ticket = ct.nro_ticket
WHERE UPPER(tt.desc_categoria) = 'CAJERO'
GROUP BY t.nombre,t.appaterno,t.apmaterno,t.numrut,t.dvrut,tt.desc_categoria,cc.nombre_ciudad
HAVING
    SUM(tc.monto_ticket) > 50000
ORDER BY SUM(tc.monto_ticket) DESC;

// Caso 3
SELECT TO_CHAR(t.numrut, 'FM999G999G999G999') || '-' || t.dvrut AS "RUT Trabajador",
INITCAP(t.nombre || ' ' || t.appaterno) || ' ' AS "Trabajador Nombre",
EXTRACT(YEAR FROM t.fecing) AS "Año Ingreso",
TRUNC(MONTHS_BETWEEN(SYSDATE, t.fecing) / 12) AS "Años Antiguedad",
COUNT(af.numrut_carga) AS"Num Cargas Familiares",
INITCAP(i.nombre_isapre) AS "Nombre Isapre",
TO_CHAR(t.sueldo_base, '$999G999G999G999') AS "Sueldo Base",
TO_CHAR(
        CASE 
            WHEN UPPER(i.nombre_isapre) = 'FONASA' 
                THEN ROUND(t.sueldo_base * 0.01)
            ELSE 0
        END,
        '$999G999G990'
    ) AS "Bono Fonasa",
TO_CHAR(
        CASE 
            WHEN TRUNC(MONTHS_BETWEEN(SYSDATE, t.fecing) / 12) <= 10
                THEN ROUND(t.sueldo_base * 0.10)
            ELSE
                ROUND(t.sueldo_base * 0.15)
        END,
        '$999G999G990'
    ) AS "Bono Antigüedad",
INITCAP(a.nombre_afp) AS "Nombre AFP",
UPPER(es.desc_estcivil) AS "Estado Civil"
FROM
    trabajador t
    JOIN isapre i  ON i.cod_isapre = t.cod_isapre
    JOIN afp a   ON a.cod_afp  = t.cod_afp   
    LEFT JOIN asignacion_familiar af ON af.numrut_t = t.numrut
    JOIN est_civil ec ON ec.numrut_t = t.numrut
    JOIN estado_civil es ON es.id_estcivil = ec.id_estcivil_est
WHERE (ec.fecter_estcivil IS NULL OR ec.fecter_estcivil > SYSDATE)
GROUP BY
    t.numrut,
    t.dvrut,
    t.nombre,
    t.appaterno,
    t.apmaterno,
    t.fecing,
    t.sueldo_base,
    i.nombre_isapre,
    a.nombre_afp,
    es.desc_estcivil  
ORDER BY
    t.numrut ASC;