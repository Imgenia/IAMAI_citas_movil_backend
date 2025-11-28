/*
  # Crear tabla business_settings

  1. Nueva Tabla business_settings
    - Configuración general del negocio
    - Horarios de apertura
    - Políticas de cancelación
    - Flujo de citas
    - Notificaciones

  2. Security - RLS habilitado
*/

-- Create business_settings table
CREATE TABLE IF NOT EXISTS business_settings (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  business_name text NOT NULL DEFAULT 'Mi Negocio',
  email text,
  phone text,
  website text,
  address text,
  description text,
  
  -- Horarios globales (JSONB con estructura de días de la semana)
  schedule jsonb DEFAULT '{
    "monday": {"active": true, "shifts": [{"start": "09:00", "end": "20:00"}]},
    "tuesday": {"active": true, "shifts": [{"start": "09:00", "end": "20:00"}]},
    "wednesday": {"active": true, "shifts": [{"start": "09:00", "end": "20:00"}]},
    "thursday": {"active": true, "shifts": [{"start": "09:00", "end": "20:00"}]},
    "friday": {"active": true, "shifts": [{"start": "09:00", "end": "20:00"}]},
    "saturday": {"active": true, "shifts": [{"start": "09:00", "end": "14:00"}]},
    "sunday": {"active": false, "shifts": []}
  }'::jsonb,
  
  -- Políticas de cancelación
  cancellation_hours integer NOT NULL DEFAULT 24,
  cancellation_unit text NOT NULL DEFAULT 'hours' CHECK (cancellation_unit IN ('minutes', 'hours', 'days')),
  
  -- Flujo de citas
  appointment_flow text NOT NULL DEFAULT 'automatic' CHECK (appointment_flow IN ('automatic', 'manual')),
  
  -- Notificaciones
  notifications jsonb DEFAULT '{
    "whatsapp": {
      "new_appointment": true,
      "cancelled_appointment": true,
      "high_workload": true
    },
    "app": {
      "daily_summary": true,
      "vip_booking": true
    }
  }'::jsonb,
  
  created_at timestamptz DEFAULT now() NOT NULL,
  updated_at timestamptz DEFAULT now() NOT NULL
);

-- Enable RLS
ALTER TABLE business_settings ENABLE ROW LEVEL SECURITY;

-- Policies
CREATE POLICY "Authenticated users can read settings"
  ON business_settings FOR SELECT TO authenticated USING (true);

CREATE POLICY "Admins can manage settings"
  ON business_settings FOR ALL TO authenticated
  USING (EXISTS (SELECT 1 FROM workers WHERE workers.id = auth.uid() AND workers.role = 'admin'))
  WITH CHECK (EXISTS (SELECT 1 FROM workers WHERE workers.id = auth.uid() AND workers.role = 'admin'));

-- Insert default settings (solo si no existe ninguno)
INSERT INTO business_settings (business_name, description)
SELECT 'Salón de Belleza AMO', 'Somos un salón moderno con parking gratuito. Ambiente relajado y productos de alta calidad. Pet-friendly.'
WHERE NOT EXISTS (SELECT 1 FROM business_settings);
