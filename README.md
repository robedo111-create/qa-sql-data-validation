# 🔍 QA Database Testing & Data Integrity with SQL

Suite de pruebas en **SQL (SQLite)** enfocada en **Quality Assurance (QA)** para auditar la integridad de datos, reglas de negocio y consistencia financiera en un modelo relacional de comercio electrónico (`users`, `products`, `orders`, `payments`).

## 📂 Estructura del repositorio

* `setup_tienda.sql` — Script DDL/DML para crear las tablas y poblar la base de datos con escenarios de prueba y anomalías intencionales.
* `tienda_qa.db` — Base de datos SQLite lista para ejecutar consultas.
* `ejercicios_qa.sql` — Casos de prueba SQL documentados con objetivo QA, consultas y hallazgos.

## 🐛 Matriz de Bugs Detectados

| ID Prueba | Escenario QA | Técnica SQL | Hallazgo / Bug Detectado |
| :--- | :--- | :--- | :--- |
| **TC-01** | Filtrado de clientes activos por ciudad | `WHERE` + `AND` | Filtra correctamente usuarios activos en CDMX excluyendo cuentas de prueba (`is_active = 0`). |
| **TC-02** | Validación de campos obligatorios | `IS NULL` | Usuario `id = 5` (`Jorge Ramírez`) registrado sin ciudad (`city = NULL`). |
| **TC-03** | Control de idempotencia (duplicados) | `GROUP BY` + `HAVING COUNT(*) > 1` | Doble orden pagada (`1001` y `1005`) para el mismo usuario, producto y fecha. |
| **TC-04** | Integridad referencial (huérfanos) | `LEFT JOIN` + `IS NULL` | Orden `1006` asociada a `user_id = 99`, inexistente en `users`. |
| **TC-05** | Reconciliación financiera | `INNER JOIN` + `<>` | Pago `503` (orden `1003`) registró `$3,000.00` en lugar de `$3,500.00` (desfase de `-$500.00`). |
| **TC-06** | Consistencia estatus vs. transacción | `LEFT JOIN` + doble condición | 0 discrepancias: todas las órdenes en estado `'paid'` cuentan con registro en `payments`. |

## 🛠️ Herramientas utilizadas
* **Visual Studio Code** (extensiones `SQLite` y `SQLite Viewer`)
* **SQLite 3**