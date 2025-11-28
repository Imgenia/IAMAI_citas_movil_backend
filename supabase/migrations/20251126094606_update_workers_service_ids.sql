/*
  # Actualizar tabla workers para usar service_ids

  1. Cambios
    - Agregar columna `service_ids` (uuid[]) para referencias a servicios
    - Mantener `specialties` temporalmente para migración
    - Agregar índice para búsquedas por servicios

  2. Notas
    - Los trabajadores ahora se vinculan directamente a servicios
    - Permite que un trabajador pueda realizar múltiples servicios
    - Facilita la gestión y evita duplicación de nombres
*/

-- Agregar columna service_ids
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_name = 'workers' AND column_name = 'service_ids'
  ) THEN
    ALTER TABLE workers ADD COLUMN service_ids uuid[] DEFAULT '{}' NOT NULL;
  END IF;
END $$;

-- Crear índice para búsquedas por servicios
CREATE INDEX IF NOT EXISTS workers_service_ids_idx ON workers USING GIN(service_ids);

-- Actualizar trabajadores existentes con algunos servicios de ejemplo
-- Miguel Ángel Torres (admin) - asignar algunos servicios
UPDATE workers 
SET service_ids = ARRAY(
  SELECT id FROM services 
  WHERE name IN ('Corte Clásico', 'Corte y Peinado', 'Permanente', 'Alisado Japonés')
  LIMIT 4
)
WHERE email = 'admin@amo.com';

-- Carlos Rodríguez (worker) - asignar servicios de barba y corte
UPDATE workers 
SET service_ids = ARRAY(
  SELECT id FROM services 
  WHERE name IN ('Corte Clásico', 'Barba y Perfilado')
  LIMIT 2
)
WHERE email = 'worker@amo.com';
