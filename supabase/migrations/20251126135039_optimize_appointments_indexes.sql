/*
  # Optimización de índices para appointments
  
  1. Nuevos Índices Compuestos
    - `appointments_worker_date_time_idx`: Para búsquedas de citas por trabajador y fecha
    - `appointments_status_date_idx`: Para filtrar por estado y fecha (ej: pendientes de hoy)
    
  2. Justificación
    - Worker + Date + Time: Query más común en calendarios de trabajadores
    - Status + Date: Filtrar citas pendientes, confirmadas de un rango de fechas
    
  3. Índices que se mantienen
    - appointments_date_time_idx: Vista general de calendario
    - appointments_client_idx: Historial de cliente
    - appointments_date_idx: Vista mensual agrupada
*/

-- Índice compuesto para búsquedas de trabajador por fecha y hora
-- Optimiza: "Citas de Juan para hoy/esta semana ordenadas por hora"
CREATE INDEX IF NOT EXISTS appointments_worker_date_time_idx 
  ON appointments(worker_id, appointment_date DESC, start_time);

-- Índice compuesto para filtrar por estado y fecha
-- Optimiza: "Todas las citas pendientes de confirmación de los próximos 7 días"
CREATE INDEX IF NOT EXISTS appointments_status_date_idx 
  ON appointments(status, appointment_date DESC) 
  WHERE status IN ('pending', 'confirmed');

-- Remover índices redundantes (el compuesto es más eficiente)
DROP INDEX IF EXISTS appointments_worker_idx;
DROP INDEX IF EXISTS appointments_status_idx;
