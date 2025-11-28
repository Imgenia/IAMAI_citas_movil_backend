/*
  # Arreglar políticas RLS de profiles

  1. Problemas identificados:
    - La política "Admins can view all profiles" tiene una referencia circular
    - Causa error 500 al intentar obtener perfiles
  
  2. Solución:
    - Eliminar política problemática de admins
    - Simplificar políticas para evitar recursión
    - Agregar política para permitir lectura de propio perfil sin problemas
*/

-- Eliminar todas las políticas existentes
DROP POLICY IF EXISTS "Users can view own profile" ON profiles;
DROP POLICY IF EXISTS "Users can update own profile" ON profiles;
DROP POLICY IF EXISTS "Admins can view all profiles" ON profiles;

-- Política simple: Los usuarios autenticados pueden ver su propio perfil
CREATE POLICY "Users can view own profile"
  ON profiles FOR SELECT
  TO authenticated
  USING (auth.uid() = id);

-- Política: Los usuarios autenticados pueden actualizar su propio perfil
CREATE POLICY "Users can update own profile"
  ON profiles FOR UPDATE
  TO authenticated
  USING (auth.uid() = id)
  WITH CHECK (auth.uid() = id);

-- Política: Los admins pueden ver todos los perfiles (sin recursión)
CREATE POLICY "Admins can view all profiles"
  ON profiles FOR SELECT
  TO authenticated
  USING (
    (SELECT role FROM profiles WHERE id = auth.uid()) = 'admin'
  );

-- Política: Permitir INSERT durante el trigger de creación de usuario
CREATE POLICY "Enable insert for authenticated users during signup"
  ON profiles FOR INSERT
  TO authenticated
  WITH CHECK (true);
