/*
  # Crear tabla appointments

  1. Nueva Tabla appointments - Gestión completa de citas
  2. Security - RLS habilitado
  3. Indexes para búsqueda
*/

CREATE TABLE IF NOT EXISTS appointments (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  client_id uuid NOT NULL REFERENCES clients(id) ON DELETE CASCADE,
  service_id uuid NOT NULL REFERENCES services(id) ON DELETE RESTRICT,
  worker_id uuid NOT NULL REFERENCES workers(id) ON DELETE RESTRICT,
  appointment_date date NOT NULL,
  start_time time NOT NULL,
  end_time time NOT NULL,
  status text NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'confirmed', 'completed', 'cancelled')),
  assignment_mode text NOT NULL DEFAULT 'automatic' CHECK (assignment_mode IN ('automatic', 'manual')),
  channel text NOT NULL CHECK (channel IN ('presencial', 'telefono', 'whatsapp', 'telegram', 'app', 'otro')),
  internal_notes text,
  cancellation_reason text,
  created_at timestamptz DEFAULT now() NOT NULL,
  updated_at timestamptz DEFAULT now() NOT NULL,
  cancelled_at timestamptz
);

CREATE INDEX IF NOT EXISTS appointments_client_idx ON appointments(client_id);
CREATE INDEX IF NOT EXISTS appointments_worker_idx ON appointments(worker_id);
CREATE INDEX IF NOT EXISTS appointments_date_idx ON appointments(appointment_date DESC);
CREATE INDEX IF NOT EXISTS appointments_status_idx ON appointments(status);
CREATE INDEX IF NOT EXISTS appointments_date_time_idx ON appointments(appointment_date, start_time);

ALTER TABLE appointments ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Authenticated users can read appointments"
  ON appointments FOR SELECT TO authenticated USING (true);

CREATE POLICY "Workers can manage appointments"
  ON appointments FOR ALL TO authenticated
  USING (worker_id = auth.uid() OR EXISTS (SELECT 1 FROM workers WHERE workers.id = auth.uid() AND workers.role = 'admin'))
  WITH CHECK (worker_id = auth.uid() OR EXISTS (SELECT 1 FROM workers WHERE workers.id = auth.uid() AND workers.role = 'admin'));
