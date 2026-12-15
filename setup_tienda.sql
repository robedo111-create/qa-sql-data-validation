DROP TABLE IF EXISTS payments;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS users;

CREATE TABLE users (
    id INTEGER PRIMARY KEY,
    full_name TEXT NOT NULL,
    email TEXT UNIQUE NOT NULL,
    city TEXT,
    is_active INTEGER DEFAULT 1,
    created_at TEXT
);

CREATE TABLE products (
    id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    category TEXT,
    price REAL NOT NULL,
    stock INTEGER NOT NULL
);

CREATE TABLE orders (
    id INTEGER PRIMARY KEY,
    user_id INTEGER,
    product_id INTEGER,
    quantity INTEGER NOT NULL,
    status TEXT NOT NULL,
    order_date TEXT,
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (product_id) REFERENCES products(id)
);

CREATE TABLE payments (
    id INTEGER PRIMARY KEY,
    order_id INTEGER,
    amount REAL,
    method TEXT,
    transaction_code TEXT,
    FOREIGN KEY (order_id) REFERENCES orders(id)
);

INSERT INTO users VALUES
(1, 'Ana Sofía Benítez', 'ana.sofia@test.com', 'CDMX', 1, '2026-10-01'),
(2, 'Carlos Mendoza', 'carlos.m@test.com', 'Querétaro', 1, '2026-10-03'),
(3, 'Laura Gómez', 'laura.g@test.com', 'Pachuca', 1, '2026-10-05'),
(4, 'Usuario Prueba Duplicado', 'ana.sofia.dup@test.com', 'CDMX', 0, '2026-10-06'),
(5, 'Jorge Ramírez', 'jorge.r@test.com', NULL, 1, '2026-10-08');

INSERT INTO products VALUES
(101, 'Laptop Dell i5', 'Electrónica', 14500.00, 10),
(102, 'Monitor 24 pulgadas', 'Electrónica', 3200.00, 15),
(103, 'Teclado Mecánico', 'Accesorios', 1100.00, 25),
(104, 'Mouse Inalámbrico', 'Accesorios', 450.00, 0);

INSERT INTO orders VALUES
(1001, 1, 101, 1, 'paid', '2026-11-01'),
(1002, 1, 103, 2, 'shipped', '2026-11-02'),
(1003, 2, 102, 1, 'paid', '2026-11-03'),
(1004, 3, 104, 1, 'cancelled', '2026-11-04'),
(1005, 1, 101, 1, 'paid', '2026-11-01'),
(1006, 99, 103, 1, 'pending', '2026-11-05');

INSERT INTO payments VALUES
(501, 1001, 14500.00, 'card', 'TXN-9001'),
(502, 1002, 2200.00, 'transfer', 'TXN-9002'),
(503, 1003, 3000.00, 'card', NULL),
(504, 1005, 14500.00, 'card', 'TXN-9005');
