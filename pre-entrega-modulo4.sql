/* ============================================================================
   PRE-ENTREGA: Consultas multicapa para análisis de negocio
   Archivo: pre-entrega-modulo4.sql
   ============================================================================ */

-- ----------------------------------------------------------------------------
-- CONSULTA 1: Rentabilidad y Desempeño por Categoría
-- Problema de negocio:
-- Identificar cuáles son las categorías de productos más relevantes en términos
-- de volumen e ingresos para optimizar el inventario y enfocar las campañas 
-- de marketing en aquellas líneas de negocio consolidadas (ingresos > $1000).
-- ----------------------------------------------------------------------------

SELECT 
    cat.nombre AS categoria,
    COALESCE(SUM(v.cantidad), 0) AS unidades_vendidas,
    COALESCE(SUM(v.cantidad * p.precio_unitario), 0.00) AS ingreso_total
FROM categorias cat
INNER JOIN productos p 
    ON cat.categoria_id = p.categoria_id
INNER JOIN ventas v 
    ON p.producto_id = v.producto_id
GROUP BY 
    cat.categoria_id, 
    cat.nombre
HAVING 
    SUM(v.cantidad * p.precio_unitario) > 1000.00
ORDER BY 
    ingreso_total DESC;


-- ----------------------------------------------------------------------------
-- CONSULTA 2: Clientes Inactivos / Sin Compras Registradas
-- Problema de negocio:
-- Detectar a los usuarios que completaron el registro en la plataforma pero 
-- aún no realizaron su primera transacción comercial, permitiendo al equipo 
-- comercial accionar campañas de activación, onboarding o cupones de bienvenida.
-- ----------------------------------------------------------------------------

SELECT 
    c.cliente_id,
    c.nombre AS nombre_cliente,
    c.email,
    COALESCE(COUNT(v.venta_id), 0) AS total_compras,
    COALESCE(SUM(v.monto_total), 0.00) AS total_gastado
FROM clientes c
LEFT JOIN ventas v 
    ON c.cliente_id = v.cliente_id
GROUP BY 
    c.cliente_id, 
    c.nombre, 
    c.email
HAVING 
    COUNT(v.venta_id) = 0
ORDER BY 
    c.cliente_id ASC;


-- ----------------------------------------------------------------------------
-- CONSULTA 3: Producto Favorito y Recencia por Cliente (Top Ranking)
-- Problema de negocio:
-- Analizar el comportamiento individual de compra determinando cuál es el 
-- producto preferido (más veces comprado) por cada cliente y la fecha de su 
-- última interacción, insumo clave para personalización de ofertas y retención.
-- ----------------------------------------------------------------------------

WITH ranking_productos_cliente AS (
    SELECT 
        c.cliente_id,
        c.nombre AS nombre_cliente,
        p.nombre AS producto_favorito,
        SUM(v.cantidad) AS total_unidades_compradas,
        MAX(v.fecha_venta) AS fecha_ultima_transaccion,
        DENSE_RANK() OVER (
            PARTITION BY c.cliente_id 
            ORDER BY SUM(v.cantidad) DESC, MAX(v.fecha_venta) DESC
        ) AS rnk
    FROM clientes c
    INNER JOIN ventas v 
        ON c.cliente_id = v.cliente_id
    INNER JOIN productos p 
        ON v.producto_id = p.producto_id
    GROUP BY 
        c.cliente_id, 
        c.nombre, 
        p.producto_id, 
        p.nombre
)
SELECT 
    cliente_id,
    nombre_cliente,
    producto_favorito,
    total_unidades_compradas,
    fecha_ultima_transaccion
FROM ranking_productos_cliente
WHERE 
    rnk = 1
ORDER BY 
    nombre_cliente ASC;