/*
  # Crear tabla de servicios

  1. Nueva Tabla
    - `services`
      - `id` (uuid, primary key) - Identificador único del servicio
      - `name` (text) - Nombre del servicio
      - `description` (text) - Descripción del servicio
      - `duration` (integer) - Duración en minutos
      - `price` (decimal) - Precio del servicio
      - `category` (text) - Categoría del servicio
      - `active` (boolean) - Si el servicio está activo
      - `created_at` (timestamptz) - Fecha de creación
      - `updated_at` (timestamptz) - Fecha de actualización

  2. Seguridad
    - Habilitar RLS en la tabla services
    - Políticas para lectura (todos los usuarios autenticados)
    - Políticas para escritura (solo administradores)
*/

-- Crear tabla services
CREATE TABLE IF NOT EXISTS services (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL,
  description text,
  duration integer NOT NULL CHECK (duration > 0),
  price decimal(10,2) NOT NULL CHECK (price >= 0),
  category text NOT NULL,
  active boolean DEFAULT true NOT NULL,
  created_at timestamptz DEFAULT now() NOT NULL,
  updated_at timestamptz DEFAULT now() NOT NULL
);

-- Crear índices para búsquedas comunes
CREATE INDEX IF NOT EXISTS services_category_idx ON services(category);
CREATE INDEX IF NOT EXISTS services_active_idx ON services(active);

-- Habilitar RLS
ALTER TABLE services ENABLE ROW LEVEL SECURITY;

-- Política: Todos los usuarios autenticados pueden leer servicios
CREATE POLICY "Usuarios autenticados pueden leer servicios"
  ON services FOR SELECT
  TO authenticated
  USING (true);

-- Política: Solo administradores pueden insertar servicios
CREATE POLICY "Solo administradores pueden crear servicios"
  ON services FOR INSERT
  TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid()
      AND profiles.role = 'admin'
    )
  );

-- Política: Solo administradores pueden actualizar servicios
CREATE POLICY "Solo administradores pueden actualizar servicios"
  ON services FOR UPDATE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid()
      AND profiles.role = 'admin'
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid()
      AND profiles.role = 'admin'
    )
  );

-- Política: Solo administradores pueden eliminar servicios
CREATE POLICY "Solo administradores pueden eliminar servicios"
  ON services FOR DELETE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid()
      AND profiles.role = 'admin'
    )
  );

-- Trigger para actualizar updated_at automáticamente
CREATE OR REPLACE FUNCTION update_services_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER services_updated_at
  BEFORE UPDATE ON services
  FOR EACH ROW
  EXECUTE FUNCTION update_services_updated_at();
