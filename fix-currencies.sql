-- Script para limpiar y recrear la tabla currencies correctamente
-- Ejecutar este script manualmente en PostgreSQL antes de correr las migraciones

-- 1. Eliminar la tabla currencies corrupta y todas sus dependencias
DROP TABLE IF EXISTS "currencies" CASCADE;

-- 2. Eliminar el registro de la migración problemática (si existe)
DELETE FROM "migrations" WHERE "name" LIKE '%AddCurrenciesTable%';
DELETE FROM "migrations" WHERE "name" LIKE '%FixCurrenciesTable%';

-- 3. Crear la tabla currencies con la estructura correcta
CREATE TABLE "currencies" (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  code varchar(3) NOT NULL UNIQUE,
  name varchar(255) NOT NULL,
  symbol varchar(10) NOT NULL,
  exchange_rate_to_usd decimal(10,6) NOT NULL DEFAULT 1.0,
  is_active boolean NOT NULL DEFAULT true,
  is_default boolean NOT NULL DEFAULT false,
  metadata jsonb NULL,
  created_at timestamp NOT NULL DEFAULT now(),
  updated_at timestamp NOT NULL DEFAULT now()
);

-- 4. Crear índice
CREATE INDEX idx_currencies_code ON currencies (code);

-- 5. Insertar las monedas por defecto
INSERT INTO currencies (code, name, symbol, exchange_rate_to_usd, is_active, is_default)
VALUES
  ('USD', 'US Dollar', '$', 1.0, true, true),
  ('EUR', 'Euro', '€', 0.92, true, false),
  ('GBP', 'British Pound', '£', 0.79, true, false),
  ('MXN', 'Mexican Peso', '$', 17.5, true, false),
  ('CAD', 'Canadian Dollar', 'C$', 1.35, true, false),
  ('AUD', 'Australian Dollar', 'A$', 1.52, true, false),
  ('JPY', 'Japanese Yen', '¥', 149.5, true, false),
  ('BRL', 'Brazilian Real', 'R$', 4.97, true, false);

-- 6. Verificar que se insertaron correctamente
SELECT * FROM currencies ORDER BY code;

-- 7. Registrar la migración como ejecutada
INSERT INTO "migrations" (timestamp, name)
VALUES (1737000100000, 'FixCurrenciesTable1737000100000');
