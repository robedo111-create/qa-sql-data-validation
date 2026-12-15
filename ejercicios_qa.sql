-- ============================================================================
-- PROYECTO: Validación de Integridad de Datos y Detección de Bugs con SQL (QA)
-- BASE DE DATOS: tienda_qa.db (SQLite)
-- AUTOR: Roberto Benítez Domínguez (GitHub: robedo111-create)
-- DESCRIPCIÓN: Suite de consultas SQL diseñadas para auditar calidad de datos,
--              detectar registros huérfanos, duplicados, valores nulos y
--              discrepancias financieras entre las tablas users, products,
--              orders y payments.
-- ============================================================================


-- ----------------------------------------------------------------------------
-- CASO DE PRUEBA 01: Filtrado compuesto de usuarios activos por ubicación
-- Objetivo QA: Verificar que los reportes/endpoints de clientes activos en CDMX
--              excluyan cuentas inactivas o de prueba deshabilitadas.
-- Resultado esperado: 1 registro (id = 1, Ana Sofía Benítez).
-- ----------------------------------------------------------------------------
SELECT *
FROM users
WHERE is_active = 1
  AND city = 'CDMX';


-- ----------------------------------------------------------------------------
-- CASO DE PRUEBA 02: Detección de campos obligatorios vacíos (NULL)
-- Objetivo QA: Identificar usuarios sin ciudad registrada (city IS NULL), lo
--              que evidencia falta de validación en el backend/API al crear
--              el perfil y riesgo de fallo en cálculo de envíos.
-- Bug detectado: Usuario id = 5 (Jorge Ramírez) tiene city = NULL.
-- ----------------------------------------------------------------------------
SELECT *
FROM users
WHERE city IS NULL;


-- ----------------------------------------------------------------------------
-- CASO DE PRUEBA 03: Detección de órdenes duplicadas (Idempotencia)
-- Objetivo QA: Detectar pedidos idénticos (mismo usuario, producto y fecha)
--              generados por doble clic o reintentos de red sin control de
--              idempotencia en el checkout.
-- Bug detectado: user_id = 1, product_id = 101 en '2026-11-01' aparece 2 veces
--                (órdenes 1001 y 1005, ambas marcadas como 'paid').
-- ----------------------------------------------------------------------------
SELECT 
  user_id,
  product_id,
  order_date,
  COUNT(*) AS total_repeticiones
FROM orders
GROUP BY user_id, product_id, order_date
HAVING COUNT(*) > 1
ORDER BY total_repeticiones DESC;


-- ----------------------------------------------------------------------------
-- CASO DE PRUEBA 04: Integridad referencial y registros huérfanos
-- Objetivo QA: Detectar órdenes en la tabla hija (orders) cuyo user_id no
--              existe en la tabla padre (users), evidenciando ausencia o
--              evasión de restricción FOREIGN KEY.
-- Bug detectado: Orden id = 1006 apunta a user_id = 99 (inexistente).
-- ----------------------------------------------------------------------------
SELECT 
  orders.id AS order_id,
  orders.user_id,
  orders.status,
  users.id AS user_encontrado
FROM orders
LEFT JOIN users
  ON orders.user_id = users.id
WHERE users.id IS NULL;


-- ----------------------------------------------------------------------------
-- CASO DE PRUEBA 05: Reconciliación financiera (Monto esperado vs. pagado)
-- Objetivo QA: Validar que el monto cobrado en payments coincida exactamente
--              con (cantidad * precio unitario) del producto ordenado.
-- Bug detectado: payment_id = 503 (order_id = 1003, Monitor 24 pulgadas) cobró
--                $3,000.00 en lugar de $3,500.00 (diferencia de -$500.00).
-- ----------------------------------------------------------------------------
SELECT 
  p.id AS payment_id,
  p.order_id,
  pr.name AS producto,
  o.quantity,
  pr.price,
  (o.quantity * pr.price) AS monto_esperado,
  p.amount AS monto_pagado,
  (p.amount - (o.quantity * pr.price)) AS diferencia
FROM orders o
INNER JOIN payments p
  ON p.order_id = o.id
INNER JOIN products pr
  ON pr.id = o.product_id
WHERE p.amount <> (o.quantity * pr.price);


-- ----------------------------------------------------------------------------
-- CASO DE PRUEBA 06: Consistencia entre estatus de orden y registro de pago
-- Objetivo QA: Verificar que ninguna orden figure con status = 'paid' sin
--              tener una transacción respaldada en la tabla payments.
-- Resultado esperado: 0 filas (todas las órdenes 'paid' tienen respaldo).
-- ----------------------------------------------------------------------------
SELECT 
  o.id AS order_id,
  o.user_id,
  o.status
FROM orders o
LEFT JOIN payments p
  ON p.order_id = o.id
WHERE o.status = 'paid'
  AND p.id IS NULL;