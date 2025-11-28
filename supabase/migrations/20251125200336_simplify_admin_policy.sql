/*
  # Simplificar política de admin para evitar recursión

  1. Cambios:
    - Eliminar política de admin que causa recursión
    - Los admins verán todos los perfiles a través de la lógica de la aplicación
    - Mantener políticas simples y sin recursión
*/

-- Eliminar política problemática de admins
DROP POLICY IF EXISTS "Admins can view all profiles" ON profiles;

-- Nota: Los administradores verán todos los perfiles a través de
-- service role key en el backend o mediante lógica específica.
-- Las políticas RLS se mantienen simples para evitar problemas de rendimiento.
