/*
  # Crear tabla clients

  1. Nueva Tabla
    - `clients`
      - `id` (uuid, primary key)
      - `name` (text) - Nombre completo
      - `phone` (text) - Teléfono
      - `email` (text) - Email opcional
      - `address` (text) - Dirección
      - `telegram_username` (text) - Usuario de Telegram
      - `telegram_id` (text) - ID de Telegram
      - `client_type` (text) - nuevo, ocasional, recurrente, vip
      - `preferred_worker_id` (uuid) - FK a workers
      - `preferred_channel` (text) - whatsapp, telegram, phone
      - `notes` (text) - Notas del administrador
      - `total_appointments` (integer) - Total de citas
      - `completed_appointments` (integer) - Citas finalizadas
      - `total_revenue` (numeric) - Facturación total
      - `last_visit_date` (date) - Última visita
      - `active` (boolean) - Cliente activo
      - `created_at` (timestamptz)
      - `updated_at` (timestamptz)

  2. Security
    - Enable RLS on `clients` table
    - Add policies for authenticated users to read
    - Add policies for admins to insert/update/delete

  3. Indexes
    - Index on name for search
    - Index on phone for search
    - Index on client_type for filtering
*/

-- Create clients table
CREATE TABLE IF NOT EXISTS clients (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL,
  phone text,
  email text,
  address text,
  telegram_username text,
  telegram_id text,
  client_type text NOT NULL DEFAULT 'nuevo' CHECK (client_type IN ('nuevo', 'ocasional', 'recurrente', 'vip')),
  preferred_worker_id uuid REFERENCES workers(id) ON DELETE SET NULL,
  preferred_channel text DEFAULT 'whatsapp' CHECK (preferred_channel IN ('whatsapp', 'telegram', 'phone', 'app')),
  notes text,
  total_appointments integer NOT NULL DEFAULT 0,
  completed_appointments integer NOT NULL DEFAULT 0,
  total_revenue numeric(10, 2) NOT NULL DEFAULT 0.00,
  last_visit_date date,
  active boolean NOT NULL DEFAULT true,
  created_at timestamptz DEFAULT now() NOT NULL,
  updated_at timestamptz DEFAULT now() NOT NULL
);

-- Create indexes
CREATE INDEX IF NOT EXISTS clients_name_idx ON clients(name);
CREATE INDEX IF NOT EXISTS clients_phone_idx ON clients(phone);
CREATE INDEX IF NOT EXISTS clients_email_idx ON clients(email);
CREATE INDEX IF NOT EXISTS clients_type_idx ON clients(client_type);
CREATE INDEX IF NOT EXISTS clients_active_idx ON clients(active);

-- Enable RLS
ALTER TABLE clients ENABLE ROW LEVEL SECURITY;

-- Policy: Authenticated users can read all clients
CREATE POLICY "Authenticated users can read clients"
  ON clients
  FOR SELECT
  TO authenticated
  USING (true);

-- Policy: Only admins can insert clients
CREATE POLICY "Admins can insert clients"
  ON clients
  FOR INSERT
  TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM workers
      WHERE workers.id = auth.uid()
      AND workers.role = 'admin'
    )
  );

-- Policy: Only admins can update clients
CREATE POLICY "Admins can update clients"
  ON clients
  FOR UPDATE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM workers
      WHERE workers.id = auth.uid()
      AND workers.role = 'admin'
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM workers
      WHERE workers.id = auth.uid()
      AND workers.role = 'admin'
    )
  );

-- Policy: Only admins can delete clients
CREATE POLICY "Admins can delete clients"
  ON clients
  FOR DELETE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM workers
      WHERE workers.id = auth.uid()
      AND workers.role = 'admin'
    )
  );

-- Insert example clients
INSERT INTO clients (name, phone, email, client_type, preferred_channel, notes, total_appointments, completed_appointments, total_revenue, last_visit_date)
VALUES 
  ('María García López', '+34 600 111 222', 'maria@email.com', 'vip', 'whatsapp', 'Cliente VIP. Siempre puntual. Prefiere citas por la mañana.', 24, 23, 890.00, '2025-11-20'),
  ('Juan Pérez Martín', '+34 600 333 444', 'juan@email.com', 'recurrente', 'whatsapp', 'Cliente recurrente cada 3 semanas.', 15, 14, 525.00, '2025-11-18'),
  ('Ana Rodríguez', '+34 600 555 666', NULL, 'ocasional', 'phone', 'Viene ocasionalmente para eventos especiales.', 5, 5, 225.00, '2025-10-15'),
  ('Carlos Fernández', '+34 600 777 888', 'carlos@email.com', 'nuevo', 'telegram', 'Cliente nuevo. Primera cita hace 2 semanas.', 2, 2, 70.00, '2025-11-12'),
  ('Laura Sánchez', '+34 600 999 000', 'laura@email.com', 'recurrente', 'whatsapp', 'Cliente fiel. Viene cada mes para tinte y corte.', 18, 17, 765.00, '2025-11-22');
