/*
  # Crear tabla de trabajadores (workers)

  1. Nueva Tabla
    - `workers`
      - `id` (uuid, primary key, FK a auth.users) - ID del usuario
      - `name` (text) - Nombre completo del trabajador
      - `email` (text) - Email del trabajador
      - `phone` (text) - Teléfono del trabajador
      - `role` (text) - Rol: 'admin' o 'worker'
      - `specialties` (text[]) - Array de especialidades
      - `schedule` (jsonb) - Horario semanal en formato JSON
      - `active` (boolean) - Si el trabajador está activo
      - `hire_date` (date) - Fecha de contratación
      - `created_at` (timestamptz) - Fecha de creación
      - `updated_at` (timestamptz) - Fecha de actualización

  2. Seguridad
    - Habilitar RLS en la tabla workers
    - Políticas para lectura (todos los usuarios autenticados)
    - Políticas para escritura (solo administradores)
    
  3. Notas
    - Esta tabla complementa la tabla profiles existente
    - Los trabajadores también tienen entrada en auth.users y profiles
    - Esta tabla agrega información específica de trabajadores (horarios, especialidades)
*/

-- Crear tabla workers
CREATE TABLE IF NOT EXISTS workers (
  id uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  name text NOT NULL,
  email text NOT NULL UNIQUE,
  phone text NOT NULL,
  role text NOT NULL CHECK (role IN ('admin', 'worker')),
  specialties text[] DEFAULT '{}' NOT NULL,
  schedule jsonb NOT NULL DEFAULT '{
    "monday": {"active": true, "start": "09:00", "end": "18:00"},
    "tuesday": {"active": true, "start": "09:00", "end": "18:00"},
    "wednesday": {"active": true, "start": "09:00", "end": "18:00"},
    "thursday": {"active": true, "start": "09:00", "end": "18:00"},
    "friday": {"active": true, "start": "09:00", "end": "18:00"},
    "saturday": {"active": false, "start": "09:00", "end": "14:00"},
    "sunday": {"active": false, "start": "09:00", "end": "14:00"}
  }'::jsonb,
  active boolean DEFAULT true NOT NULL,
  hire_date date DEFAULT CURRENT_DATE NOT NULL,
  created_at timestamptz DEFAULT now() NOT NULL,
  updated_at timestamptz DEFAULT now() NOT NULL
);

-- Crear índices
CREATE INDEX IF NOT EXISTS workers_email_idx ON workers(email);
CREATE INDEX IF NOT EXISTS workers_role_idx ON workers(role);
CREATE INDEX IF NOT EXISTS workers_active_idx ON workers(active);

-- Habilitar RLS
ALTER TABLE workers ENABLE ROW LEVEL SECURITY;

-- Política: Todos los usuarios autenticados pueden leer trabajadores activos
CREATE POLICY "Usuarios autenticados pueden leer trabajadores"
  ON workers FOR SELECT
  TO authenticated
  USING (true);

-- Política: Solo administradores pueden insertar trabajadores
CREATE POLICY "Solo administradores pueden crear trabajadores"
  ON workers FOR INSERT
  TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid()
      AND profiles.role = 'admin'
    )
  );

-- Política: Solo administradores pueden actualizar trabajadores
CREATE POLICY "Solo administradores pueden actualizar trabajadores"
  ON workers FOR UPDATE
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

-- Política: Solo administradores pueden eliminar trabajadores
CREATE POLICY "Solo administradores pueden eliminar trabajadores"
  ON workers FOR DELETE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid()
      AND profiles.role = 'admin'
    )
  );

-- Trigger para actualizar updated_at automáticamente
CREATE OR REPLACE FUNCTION update_workers_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER workers_updated_at
  BEFORE UPDATE ON workers
  FOR EACH ROW
  EXECUTE FUNCTION update_workers_updated_at();
