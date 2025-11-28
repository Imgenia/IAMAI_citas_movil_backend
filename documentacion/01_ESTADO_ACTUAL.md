# Estado Actual del Proyecto AMO
**Última actualización:** 26 de Noviembre de 2025
**Versión:** 0.8.0 (Frontend Completo + Base de Datos Funcional)

---

## 📋 Resumen Ejecutivo

Este documento detalla el estado actual de la plataforma AMO, una aplicación PWA para gestión de citas en negocios de servicios (peluquerías, clínicas, etc.).

**Estado actual:** Frontend funcional completo con base de datos Supabase operativa. Incluye gestión completa de citas, clientes, servicios, trabajadores, conversaciones y configuración del negocio. Dashboard administrativo con métricas en tiempo real. Sistema totalmente funcional y listo para migración a backend Python + MySQL.

---

## 🎯 Visión del Proyecto

Plataforma SaaS vertical de gestión de citas con:
- **Obsesión por UX Mobile-First**
- **3 roles:** Administrador, Trabajadores, Clientes
- **Filosofía:** "Información compleja, interacción simple"

### Documentos de Referencia
- `00_Reflexiones de la plataforma AMO_v01.docx` - Visión y requisitos
- `01_Estudio de pantallas_El proyecto detallado.docx` - Estructura de navegación
- `02_Informe marco.docx` - **Documento principal** con especificaciones UX/UI
- `03_Plan de implementacion.docx` - Estrategia por fases

---

## ✅ Funcionalidades Implementadas

### 1. Sistema de Autenticación (Temporal)
**Ubicación:** `src/contexts/AuthContext.tsx`

#### Características:
- ✅ Login con email/password
- ✅ JWT tokens (Supabase Auth)
- ✅ Sesión persistente en localStorage
- ✅ Protección de rutas por rol
- ✅ Context API para estado global

#### Roles Implementados:
- `admin` - Administrador del negocio
- `worker` - Trabajador/Empleado

**✅ OPERATIVO:** Sistema completamente funcional con Supabase PostgreSQL. Todas las tablas implementadas con datos reales y RLS configurado.

**⚠️ MIGRACIÓN PENDIENTE:** Sistema listo para migrar a backend Python + MySQL según documentación técnica.

---

### 2. Pantalla de Login
**Ubicación:** `src/components/Login.tsx`

#### Características:
- ✅ Formulario responsive mobile-first
- ✅ Validación de credenciales
- ✅ Manejo de errores visuales
- ✅ Estados de carga
- ✅ Diseño según guías UX del informe marco

#### Flujo Actual:
```
Usuario ingresa credenciales
    ↓
AuthContext.signIn() → Supabase Auth
    ↓
Obtiene JWT + Profile desde tabla profiles
    ↓
Guarda sesión en estado + localStorage
    ↓
Redirección según rol
```

---

### 3. Pantalla del Trabajador (WorkerHome)
**Ubicación:** `src/components/WorkerHome.tsx`

#### Características Implementadas:
✅ **Mega-Tarjeta Central (60% pantalla)**
- Cita activa con toda la información
- Estado visual: "En curso", "Pendiente", etc.
- Temporizador de progreso
- Información del cliente, servicio, duración, precio

✅ **Lista de Próximas Citas**
- Tarjetas enriquecidas con iconografía
- Sistema de colores semántico (amarillo = pendiente)
- Vista vertical optimizada para móvil

✅ **Barra de Acciones Inferior (Zona del Pulgar)**
- Botones grandes (>48px altura)
- "Finalizar" (verde), "Cancelar" (rojo)
- "Iniciar Siguiente Cita" (azul principal)

✅ **Header con Información del Usuario**
- Nombre/email del trabajador
- Botón de logout
- Fecha actual
- **NUEVO:** Botón de calendario para acceder a vista de citas

#### Principios UX Aplicados:
- ✅ Mobile-First
- ✅ Zona del pulgar para acciones críticas
- ✅ Touch targets mínimo 48px
- ✅ Colores semánticos (verde/amarillo/rojo/azul)
- ✅ Iconografía para escaneo rápido
- ✅ Sin inputs de teclado innecesarios

**⚠️ DATOS ACTUALES:** Mock data estática. Debe conectarse a API backend.

---

### 4. Dashboard del Administrador (AdminDashboard)
**Ubicación:** `src/components/AdminDashboard.tsx`

#### Características Implementadas:
✅ **Header con Selector de Contexto Temporal**
- Centro de Mando
- Nombre del administrador
- Selector Hoy / Semana / Mes
- Botón de logout

✅ **Carrusel de KPIs (Métricas Clave)**
- Ingresos Reales con objetivo y progreso
- Carga de Trabajo (porcentaje)
- Volumen de Citas (confirmadas/pendientes)
- Ticket Medio
- Canal TOP de reservas
- Tasa de Conversión
- Scroll horizontal con flechas de navegación
- Tarjetas con gradientes y progreso visual

✅ **Mapa de Calor / Ocupación**
- Toggle Densidad / Calendario
- Vista Hoy: Franjas horarias con saturación y citas simultáneas
- Vista Semana: 7 días x 3 bloques (Mañana/Tarde/Noche)
- Vista Mes: Promedio de todos los días del mes
- Sistema de colores semáforo (gris, azul, amarillo, naranja, rojo)
- Leyenda de colores explicativa
- Click en bloque abre bottom sheet con citas

✅ **Bottom Sheet - Detalle de Bloque**
- Se desliza desde abajo al hacer click en cualquier bloque
- Muestra todas las citas de ese bloque horario
- Información completa: hora, cliente, servicio, trabajador, estado
- Botón de editar en cada cita
- Click fuera para cerrar

✅ **Editor de Citas (Modal Compartido)**
- Formulario completo con todos los campos editables
- Cliente (texto libre)
- Servicio (selector con 12+ servicios predefinidos)
- Trabajador (Laura, Carlos, Miguel, María)
- Hora (selector nativo)
- Duración en minutos (incrementos de 15)
- Estado (Confirmada, Pendiente, Completada, Cancelada)
- Botón Guardar Cambios
- Botón Cancelar Cita con confirmación doble

✅ **Navegación Inferior (Bottom Nav)**
- Inicio (Dashboard)
- Calendario (AdminCalendar)
- Servicios (placeholder)
- Personal (placeholder)
- Configuración (placeholder)
- Iconos y etiquetas claras
- Selección visual en azul

#### Principios UX Aplicados:
- ✅ Mobile-First con diseño responsive
- ✅ Tarjetas con gradientes para métricas principales
- ✅ Sistema de colores semántico consistente
- ✅ Iconografía clara y representativa
- ✅ Información jerárquica y escaneable
- ✅ Touch targets grandes (>48px)

**⚠️ DATOS ACTUALES:** Mock data estática. Debe conectarse a API backend endpoint `/stats/dashboard`

**📋 PENDIENTE:**
- Implementar módulos de Servicios, Personal, Configuración
- Conectar con API real para estadísticas dinámicas
- Persistir cambios de citas en base de datos

---

### 5. Calendario del Administrador (AdminCalendar)
**Ubicación:** `src/components/AdminCalendar.tsx`

#### Características Implementadas:
✅ **Selector de Vista (Tabs)**
- Hoy / Semana / Mes
- Diseño con fondo gris y selección blanca con sombra
- Transiciones suaves

✅ **Vista HOY**
- Navegación día a día con flechas izquierda/derecha
- Título dinámico con fecha completa
- Lista de todas las citas del día seleccionado
- Contador de citas
- Botón "Nueva Cita"
- Cada cita muestra: hora, duración, cliente, servicio, trabajador, estado
- Click en cita abre modal de detalle

✅ **Vista SEMANA**
- Navegación semana a semana con flechas
- Título "Semana del [fecha]"
- 7 tarjetas verticales (una por día)
- Día actual destacado con borde azul y badge "HOY"
- Todas las citas visibles por día
- Contador de citas por día
- Botón "Nueva Cita"

✅ **Vista MES**
- Navegación mes a mes con flechas
- Título con mes y año
- Cuadrícula 7x6 (L-M-X-J-V-S-D)
- Día actual con círculo azul
- Indicadores de puntos (hasta 3) para días con citas
- Click en día abre modal con todas las citas
- Días de otros meses en gris claro

✅ **Modal de Detalle de Cita**
- Bottom sheet que se desliza desde abajo
- Información completa: estado, hora, duración, cliente, servicio, trabajador
- Badge de estado con colores semánticos
- Botón "Editar Cita" que abre el editor
- Click fuera para cerrar

✅ **Edición de Citas**
- Usa el mismo componente AppointmentEditor compartido
- Guarda cambios en estado local
- Elimina/cancela citas
- Funciona en las 3 vistas

✅ **Datos de Ejemplo**
- 57+ citas distribuidas en todo el mes
- Variedad de servicios (cortes, tintes, mechas, alisados, etc.)
- 4 trabajadores (Laura, Carlos, Miguel, María)
- Estados variados (confirmada, pendiente, completada, cancelada)
- Duraciones realistas (30-180 minutos)

#### Principios UX Aplicados:
- ✅ Mobile-First
- ✅ Navegación intuitiva con flechas
- ✅ Touch targets grandes
- ✅ Colores semánticos consistentes
- ✅ Bottom sheets para máxima usabilidad móvil

**⚠️ DATOS ACTUALES:** Mock data estática. Debe conectarse a API backend.

---

### 6. Calendario del Trabajador (WorkerCalendar)
**Ubicación:** `src/components/WorkerCalendar.tsx`

#### Características Implementadas:
✅ **Vista Semanal (Por defecto)**
- Lista vertical de 7 días de la semana actual
- Todas las citas mostradas completas por día
- Navegación entre semanas con flechas
- Día actual destacado con borde azul
- Contador de citas por día
- Estado visual de cada cita (pendiente, confirmada, completada)

✅ **Vista Mensual**
- Calendario completo del mes en cuadrícula 7x6
- Muestra hasta 2 citas por día con horarios
- Indicador "+X más" si hay más citas
- Click en día con citas abre modal de detalles
- Días del mes actual vs días de meses adyacentes diferenciados
- Día actual con círculo azul destacado

✅ **Alternancia entre Vistas**
- Botón en header para cambiar entre vista semanal/mensual
- Icono de cuadrícula (LayoutGrid) para vista mensual
- Icono de lista (List) para vista semanal
- Estado de vista persistente durante la sesión

✅ **Navegación**
- Semana a semana en vista semanal
- Mes a mes en vista mensual
- Botón de volver a "Mi Jornada"
- Rango de fechas visible en header

✅ **Modal de Detalles de Día** (vista mensual)
- Se desliza desde abajo al clickear un día
- Muestra todas las citas del día seleccionado
- Información completa: cliente, servicio, horario, precio, estado
- Botón X para cerrar

✅ **Leyenda de Estados** (vista mensual)
- Indicadores visuales de colores
- Amarillo = Pendiente
- Verde = Confirmada
- Azul = Completada
- Rojo = Cancelada

#### Principios UX Aplicados:
- ✅ Mobile-First (optimizado para pantallas pequeñas)
- ✅ Touch targets grandes para interacciones
- ✅ Transiciones suaves entre vistas
- ✅ Colores semánticos consistentes
- ✅ Información jerárquica clara

**⚠️ DATOS ACTUALES:** Mock data estática. Debe conectarse a API backend.

---

### 7. Gestor de Servicios (ServicesManager)
**Ubicación:** `src/components/ServicesManager.tsx`

#### Características Implementadas:
✅ **Vista de Lista de Servicios**
- Lista completa de todos los servicios del negocio
- 8 servicios de ejemplo precargados
- Tarjetas con información completa
- Indicadores visuales de estado (activo/inactivo)
- Contador de servicios visible

✅ **Filtrado y Búsqueda**
- Filtro por categoría (Todos, Corte, Coloración, Tratamiento, Barba, Peinado, Otros)
- Toggle para mostrar/ocultar servicios inactivos
- Scroll horizontal de categorías
- Actualización en tiempo real

✅ **Categorías Predefinidas**
- Corte (azul)
- Coloración (morado)
- Tratamiento (verde)
- Barba (naranja)
- Peinado (rosa)
- Otros (gris)
- Sistema de colores consistente

✅ **Editor de Servicios (Modal)**
- Formulario completo para crear/editar
- Campos: nombre, descripción, categoría, duración, precio, activo
- Validación de campos requeridos
- Checkbox para activar/desactivar servicio
- Bottom sheet responsive

✅ **Acciones sobre Servicios**
- Crear nuevo servicio
- Editar servicio existente
- Activar/Desactivar servicio
- Eliminar servicio con confirmación
- Estado guardado en memoria local

✅ **Información Mostrada por Servicio**
- Nombre y descripción
- Categoría con badge de color
- Duración en minutos (icono reloj)
- Precio en euros (icono moneda)
- Estado activo/inactivo
- Botones de acción (activar/desactivar, editar, eliminar)

✅ **Servicios de Ejemplo:**
1. Corte Clásico - 30 min - 15€
2. Corte y Peinado - 45 min - 25€
3. Tinte Completo - 90 min - 45€
4. Mechas - 120 min - 65€
5. Barba y Perfilado - 20 min - 10€
6. Alisado Japonés - 180 min - 120€
7. Peinado Especial - 60 min - 35€
8. Permanente - 150 min - 80€ (inactivo)

#### Principios UX Aplicados:
- ✅ Mobile-First
- ✅ Filtros accesibles en header sticky
- ✅ Tarjetas con información clara y jerarquizada
- ✅ Colores semánticos por categoría
- ✅ Bottom sheet para editor
- ✅ Confirmación antes de eliminar
- ✅ Estado visual claro (activo/inactivo)

**⚠️ INTEGRACIÓN:** Actualmente guarda en estado local. Debe conectarse a API `/services` (GET, POST, PATCH, DELETE).

---

### 8. Gestor de Personal (TeamManager)
**Ubicación:** `src/components/TeamManager.tsx`

#### Características Implementadas:
✅ **Vista de Lista de Trabajadores**
- Lista completa de todo el personal del negocio
- 4 trabajadores de ejemplo precargados
- Tarjetas con información completa
- Indicadores visuales de estado (activo/inactivo)
- Contador de miembros visible

✅ **Filtrado de Personal**
- Filtro por estado: Activos / Inactivos / Todos
- Botones de toggle en header
- Actualización en tiempo real

✅ **Editor de Trabajadores (Modal)**
- Formulario completo dividido en secciones
- **Información Básica:** nombre, email, teléfono, rol, fecha de ingreso
- **Especialidades:** selector múltiple con 10 especialidades disponibles
- **Horario Semanal:** configuración día por día con horarios personalizados
- Validación de campos requeridos
- Bottom sheet responsive con scroll

✅ **Gestión de Especialidades**
- 10 especialidades predefinidas: Corte, Coloración, Mechas, Permanente, Alisado, Tratamientos, Peinados, Barba, Manicura, Pedicura
- Selector desplegable para añadir
- Tags con opción de eliminar
- Múltiples especialidades por trabajador

✅ **Configuración de Horarios**
- Horario semanal completo (7 días)
- Checkbox para activar/desactivar cada día
- Hora de inicio y fin personalizada por día
- Validación de rangos horarios

✅ **Roles de Usuario**
- Trabajador (worker) - Badge azul
- Administrador (admin) - Badge morado
- Selector en el editor

✅ **Acciones sobre Personal**
- Crear nuevo trabajador
- Editar trabajador existente
- Activar/Desactivar trabajador
- Eliminar trabajador con confirmación
- Estado guardado en memoria local

✅ **Información Mostrada por Trabajador**
- Nombre completo
- Rol con badge de color
- Email, teléfono y fecha de ingreso
- Especialidades (tags verdes)
- Días de trabajo por semana
- Estado activo/inactivo
- Botones de acción

✅ **Trabajadores de Ejemplo:**
1. **Laura Martínez** (Worker)
   - Especialidades: Corte, Coloración, Mechas
   - Horario: L-V 9:00-18:00, S 9:00-14:00
   - Activa desde 15/01/2023

2. **Carlos Rodríguez** (Worker)
   - Especialidades: Barba, Corte
   - Horario: L-V 10:00-19:00
   - Activo desde 20/03/2023

3. **Miguel Ángel Torres** (Admin)
   - Especialidades: Corte, Permanente, Alisado, Tratamientos
   - Horario: L-V 9:00-20:00, S 9:00-15:00
   - Activo desde 10/06/2022

4. **María González** (Worker)
   - Especialidades: Peinados, Manicura, Pedicura, Coloración
   - Horario: L,M,J,V 11:00-20:00, S 10:00-16:00 (no trabaja miércoles)
   - Activa desde 05/09/2023

#### Principios UX Aplicados:
- ✅ Mobile-First
- ✅ Filtros rápidos en header sticky
- ✅ Tarjetas con información jerárquica y completa
- ✅ Colores semánticos por rol
- ✅ Bottom sheet para editor con secciones organizadas
- ✅ Confirmación antes de eliminar
- ✅ Estado visual claro (activo/inactivo)
- ✅ Horario semanal visual y fácil de configurar

**⚠️ INTEGRACIÓN:** Actualmente guarda en estado local. Debe conectarse a API `/workers` o `/users?role=worker,admin` (GET, POST, PATCH, DELETE).

---

### 9. Editor de Citas (AppointmentEditor)
**Ubicación:** `src/components/AppointmentEditor.tsx`

#### Características Implementadas:
✅ **Componente Compartido Reutilizable**
- Usado tanto en AdminCalendar como AdminDashboard
- Interface TypeScript exportada
- Props: appointment, onSave, onDelete, onClose

✅ **Formulario Completo**
- Campo Cliente (input texto)
- Selector de Servicio (12+ servicios predefinidos)
- Selector de Trabajador (4 trabajadores)
- Input de Hora (time picker nativo)
- Input de Duración en minutos (number, step 15)
- Selector de Estado (4 estados posibles)

✅ **Acciones**
- Botón "Guardar Cambios" (azul, con icono Save)
- Botón "Cancelar Cita" (rojo, con icono Trash)
- Confirmación de cancelación en dos pasos
- Cierre con X o click fuera del modal

✅ **Validación y UX**
- Focus ring azul en campos activos
- Diseño bottom sheet (85% altura)
- Scroll interno si contenido es largo
- Estados visuales claros

✅ **Servicios Predefinidos:**
- Corte Clásico
- Corte Moderno
- Corte y Barba
- Barba
- Afeitado
- Tinte
- Mechas
- Coloración
- Permanente
- Alisado
- Peinado
- Corte y Peinado

**⚠️ INTEGRACIÓN:** Actualmente guarda en estado local. Debe conectarse a API `/appointments/:id` (PATCH) y `/appointments/:id` (DELETE).

---

## 🗄️ Base de Datos Actual (Supabase PostgreSQL)

**Estado:** ✅ 8 tablas operativas con datos reales y RLS configurado

### Resumen de Tablas Implementadas:

| Tabla | Registros | Estado | RLS | Descripción |
|-------|-----------|--------|-----|-------------|
| `profiles` | 2 | ✅ Operativa | ✅ | Usuarios y autenticación |
| `services` | 9 | ✅ Operativa | ✅ | Catálogo de servicios |
| `workers` | 2 | ✅ Operativa | ✅ | Personal y horarios |
| `clients` | 5 | ✅ Operativa | ✅ | Base de clientes |
| `appointments` | 9 | ✅ Operativa | ✅ | Citas y reservas |
| `conversations` | 3 | ✅ Operativa | ✅ | Conversaciones con clientes |
| `messages` | 8 | ✅ Operativa | ✅ | Mensajes de conversaciones |
| `business_settings` | 1 | ✅ Operativa | ✅ | Configuración del negocio |

**Total registros:** 39 registros con datos reales

### 1. Tabla: `profiles` (Autenticación)

```sql
CREATE TABLE profiles (
  id uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  email text NOT NULL,
  role text NOT NULL CHECK (role IN ('admin', 'worker')),
  full_name text,
  created_at timestamptz DEFAULT now() NOT NULL,
  updated_at timestamptz DEFAULT now() NOT NULL
);
```

**Datos actuales:** 2 usuarios (1 admin + 1 worker)

### 2. Tabla: `services` (Catálogo de Servicios)

```sql
CREATE TABLE services (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL,
  description text,
  duration integer NOT NULL CHECK (duration > 0),
  price numeric NOT NULL CHECK (price >= 0),
  category text NOT NULL,
  active boolean DEFAULT true,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);
```

**Datos actuales:** 9 servicios (8 activos + 1 inactivo)
**Categorías:** Corte, Coloración, Tratamiento, Barba, Peinado, Otros

### 3. Tabla: `workers` (Personal)

```sql
CREATE TABLE workers (
  id uuid PRIMARY KEY REFERENCES auth.users(id),
  name text NOT NULL,
  email text UNIQUE NOT NULL,
  phone text,
  role text CHECK (role IN ('admin', 'worker')),
  service_ids uuid[] DEFAULT '{}',
  schedule jsonb DEFAULT '{...}',
  active boolean DEFAULT true,
  hire_date date DEFAULT CURRENT_DATE,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);
```

**Datos actuales:** 2 trabajadores con horarios y servicios asignados
**Características:** Múltiples turnos por día, servicios especializados

### 4. Tabla: `clients` (Clientes)

```sql
CREATE TABLE clients (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL,
  phone text,
  email text,
  address text,
  telegram_username text,
  telegram_id text,
  client_type text DEFAULT 'nuevo' CHECK (client_type IN ('nuevo', 'ocasional', 'recurrente', 'vip')),
  preferred_worker_id uuid REFERENCES workers(id),
  preferred_channel text DEFAULT 'whatsapp',
  notes text,
  total_appointments integer DEFAULT 0,
  completed_appointments integer DEFAULT 0,
  total_revenue numeric DEFAULT 0.00,
  last_visit_date date,
  active boolean DEFAULT true,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);
```

**Datos actuales:** 5 clientes con diferentes tipos y canales preferidos

### 5. Tabla: `appointments` (Citas)

```sql
CREATE TABLE appointments (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  client_id uuid REFERENCES clients(id),
  service_id uuid REFERENCES services(id),
  worker_id uuid REFERENCES workers(id),
  appointment_date date NOT NULL,
  start_time time NOT NULL,
  end_time time NOT NULL,
  status text DEFAULT 'pending' CHECK (status IN ('pending', 'confirmed', 'completed', 'cancelled')),
  assignment_mode text DEFAULT 'automatic',
  channel text CHECK (channel IN ('presencial', 'telefono', 'whatsapp', 'telegram', 'app', 'otro')),
  internal_notes text,
  cancellation_reason text,
  cancelled_at timestamptz,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);
```

**Datos actuales:** 9 citas activas con diferentes estados
**Índices optimizados** para consultas por fecha, trabajador y cliente

### 6. Tabla: `conversations` (Conversaciones)

```sql
CREATE TABLE conversations (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  client_id uuid REFERENCES clients(id),
  channel text CHECK (channel IN ('whatsapp', 'telegram', 'email', 'app')),
  status text DEFAULT 'active',
  last_message_at timestamptz DEFAULT now(),
  sentiment text DEFAULT 'neutral',
  last_intent text,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);
```

**Datos actuales:** 3 conversaciones activas

### 7. Tabla: `messages` (Mensajes)

```sql
CREATE TABLE messages (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  conversation_id uuid REFERENCES conversations(id),
  sender_type text CHECK (sender_type IN ('client', 'iamai')),
  content text NOT NULL,
  sentiment text DEFAULT 'neutral',
  intent text,
  metadata jsonb DEFAULT '{}',
  sent_at timestamptz DEFAULT now(),
  created_at timestamptz DEFAULT now()
);
```

**Datos actuales:** 8 mensajes en conversaciones

### 8. Tabla: `business_settings` (Configuración)

```sql
CREATE TABLE business_settings (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  business_name text DEFAULT 'Mi Negocio',
  email text,
  phone text,
  website text,
  address text,
  description text,
  schedule jsonb,
  cancellation_hours integer DEFAULT 24,
  cancellation_unit text DEFAULT 'hours',
  appointment_flow text DEFAULT 'automatic',
  notifications jsonb,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);
```

**Datos actuales:** 1 registro con configuración del negocio

### Row Level Security (RLS)

**✅ Todas las tablas tienen RLS habilitado**

- **Permisos por rol:** admin (completo), worker (limitado), público (solo lectura específica)
- **Políticas implementadas:** SELECT, INSERT, UPDATE, DELETE según rol
- **Seguridad:** auth.uid() para verificación de identidad

### Relaciones entre Tablas

```
auth.users (Supabase Auth)
    ↓ (id)
profiles ← → workers
                ↓ (worker_id)
            appointments
                ↓ (client_id, service_id)
    clients ← → services
        ↓ (client_id)
    conversations
        ↓ (conversation_id)
    messages

business_settings (configuración global)
```

**🔄 MIGRACIÓN:** Ver documento `03_MIGRACION_BASE_DATOS.md` para esquema completo en MySQL

---

## 📦 Stack Tecnológico Actual

### Frontend (React + TypeScript)
```json
{
  "dependencies": {
    "@supabase/supabase-js": "^2.57.4",
    "lucide-react": "^0.344.0",
    "react": "^18.3.1",
    "react-dom": "^18.3.1"
  },
  "devDependencies": {
    "typescript": "^5.5.3",
    "vite": "^5.4.2",
    "tailwindcss": "^3.4.1"
  }
}
```

### Herramientas:
- **Vite** - Build tool
- **Tailwind CSS** - Estilos utility-first
- **Lucide React** - Iconografía
- **Supabase Client** - Auth + Database (temporal)

---

## 📁 Estructura de Archivos

```
project/
├── src/
│   ├── components/
│   │   ├── Login.tsx              # Pantalla de login
│   │   ├── WorkerHome.tsx         # Dashboard del trabajador
│   │   ├── WorkerCalendar.tsx     # Calendario trabajador (semanal/mensual)
│   │   ├── AdminDashboard.tsx     # Dashboard administrador (KPIs + mapa calor)
│   │   ├── AdminCalendar.tsx      # Calendario admin (hoy/semana/mes)
│   │   └── AppointmentEditor.tsx  # Editor de citas (compartido)
│   ├── contexts/
│   │   └── AuthContext.tsx        # Contexto de autenticación
│   ├── lib/
│   │   └── supabase.ts            # Cliente Supabase (temporal)
│   ├── App.tsx                    # Routing y protección de rutas
│   ├── main.tsx                   # Entry point
│   └── index.css                  # Estilos globales
├── public/                        # Assets estáticos
├── documentacion/                 # 📚 Documentación técnica
│   ├── 01_ESTADO_ACTUAL.md        # Este documento (estado del frontend)
│   ├── 02_API_ENDPOINTS.md        # Especificación completa de API
│   ├── 03_MIGRACION_BASE_DATOS.md # Guía de migración a MySQL
│   ├── 04_ARQUITECTURA.md         # Arquitectura del sistema
│   └── 05_PLAN_DESPLIEGUE.md      # Plan de despliegue en Hostinger
├── supabase/
│   └── migrations/                # Migraciones de BD (temporal)
│       ├── 20251125175027_create_profiles_table.sql
│       ├── 20251125200317_fix_rls_policies.sql
│       └── 20251125200336_simplify_admin_policy.sql
├── dist/                          # Build de producción
│   ├── index.html
│   └── assets/
├── .env                           # Variables de entorno (Supabase)
├── package.json                   # Dependencias
├── vite.config.ts                 # Configuración de Vite
├── tailwind.config.js             # Configuración de Tailwind
├── SETUP_AUTH.md                  # Setup de autenticación actual
└── CREAR_USUARIOS.md              # Guía para crear usuarios de prueba

Documentos de diseño (externos):
├── 00_Reflexiones de la plataforma AMO_v01.docx
├── 01_Estudio de pantallas_El proyecto detallado.docx
├── 02_Informe marco.docx          # ⭐ DOCUMENTO PRINCIPAL
└── 03_Plan de implementacion.docx
```

---

## 🎨 Componentes UI Reutilizables

### Botones (Tailwind Classes)
```typescript
// Botón primario (acciones principales)
className="bg-blue-600 text-white py-4 rounded-xl font-semibold hover:bg-blue-700"

// Botón éxito (finalizar, confirmar)
className="bg-green-600 text-white py-4 rounded-xl font-semibold hover:bg-green-700"

// Botón peligro (cancelar, eliminar)
className="bg-red-600 text-white py-4 rounded-xl font-semibold hover:bg-red-700"
```

### Tarjetas (Cards)
```typescript
// Tarjeta básica
className="bg-white rounded-2xl shadow p-4"

// Mega-tarjeta (cita activa)
className="bg-gradient-to-br from-blue-500 to-blue-600 rounded-3xl shadow-2xl p-6 text-white min-h-[60vh]"

// Tarjeta de lista
className="p-3 bg-gray-50 rounded-xl"
```

### Colores Semánticos (Sistema Semáforo)
```css
- Verde (#10B981) - Confirmada, En curso, Éxito
- Amarillo (#F59E0B) - Pendiente, Advertencia
- Rojo (#EF4444) - Cancelada, Error, Peligro
- Azul (#2563EB) - Finalizada, Información, Primario
- Gris (#6B7280) - Neutral, Deshabilitado
```

---

## 🔌 Integraciones Actuales

### Supabase (Temporal)
- **Auth:** Autenticación con JWT
- **Database:** Tabla profiles
- **RLS:** Políticas de seguridad

**Variables de entorno:**
```env
VITE_SUPABASE_URL=https://xxx.supabase.co
VITE_SUPABASE_ANON_KEY=eyJhbG...
```

---

## 🔗 Integración con Backend (Puntos de Conexión)

### Endpoints que el Frontend Consumirá:

#### WorkerHome (Dashboard Trabajador):
- `GET /appointments/worker/today` - Cita actual y próximas citas
- `PATCH /appointments/:id/start` - Iniciar cita
- `PATCH /appointments/:id/complete` - Finalizar cita
- `PATCH /appointments/:id/cancel` - Cancelar cita

#### WorkerCalendar:
- `GET /appointments/worker/week?start_date={date}` - Citas de la semana
- `GET /appointments/worker/month?year={year}&month={month}` - Citas del mes
- `GET /appointments/:id` - Detalle de una cita

#### AdminDashboard:
- `GET /stats/dashboard?start_date={date}&end_date={date}` - KPIs y métricas
- `GET /stats/occupancy?view={today|week|month}&date={date}` - Mapa de calor

#### AdminCalendar:
- `GET /appointments/admin/all?view={day|week|month}&date={date}` - Todas las citas
- `PATCH /appointments/:id` - Editar cita
- `DELETE /appointments/:id` - Eliminar cita
- `POST /appointments` - Crear nueva cita

#### AppointmentEditor:
- `PATCH /appointments/:id` - Guardar cambios
- `DELETE /appointments/:id` - Cancelar/eliminar cita

#### ServicesManager:
- `GET /services` - Obtener todos los servicios
- `GET /services/:id` - Obtener detalle de un servicio
- `POST /services` - Crear nuevo servicio
- `PATCH /services/:id` - Actualizar servicio
- `DELETE /services/:id` - Eliminar servicio

#### TeamManager:
- `GET /users?role=worker,admin` - Obtener trabajadores y admins
- `GET /users/:id` - Obtener detalle de un trabajador
- `POST /users` - Crear nuevo trabajador
- `PATCH /users/:id` - Actualizar trabajador
- `DELETE /users/:id` - Eliminar trabajador
- `PATCH /users/:id/schedule` - Actualizar horario

### Estructura de Datos Mock Actual:

**Appointment Interface:**
```typescript
interface Appointment {
  id: string;                    // UUID único
  time: string;                  // HH:MM formato 24h
  client: string;                // Nombre del cliente
  service: string;               // Nombre del servicio
  worker: string;                // Nombre del trabajador
  duration: number;              // Minutos
  status: 'confirmed' | 'pending' | 'completed' | 'cancelled';
}
```

**Actualmente hay 57+ citas mock distribuidas en el mes de noviembre.**

---

## ⚠️ Limitaciones Conocidas

1. **Datos Mock:**
   - Todas las citas son datos estáticos hardcodeados
   - Las estadísticas del dashboard son valores fijos
   - El mapa de calor usa datos de ejemplo
   - Las ediciones de citas se guardan solo en estado local (se pierden al recargar)
   - No hay persistencia en base de datos

2. **Funcionalidad Pendiente:**
   - Módulo de Configuración (ajustes del negocio)
   - Vista de clientes finales (reservas online)
   - Notificaciones push
   - Sistema de mensajería
   - Gestión de clientes (CRUD de clientes)
   - Informes y estadísticas avanzadas

3. **Panel Admin:**
   - Dashboard principal implementado con KPIs y mapa de calor
   - Calendario completo con 3 vistas
   - Editor de citas funcional
   - Gestión de servicios completa (CRUD)
   - Gestión de personal completa (CRUD con horarios)
   - Faltan módulos: Clientes, Configuración

4. **Supabase Temporal:**
   - Solo se usa para autenticación (tabla profiles)
   - Toda la autenticación debe migrarse a backend Python
   - Base de datos debe migrarse a MySQL
   - Tablas de citas, servicios, clientes, etc. deben crearse en MySQL

---

## 📊 Métricas del Proyecto

- **Componentes React:** 9 (Login, WorkerHome, WorkerCalendar, AdminDashboard, AdminCalendar, AppointmentEditor, ServicesManager, TeamManager, App)
- **Contextos:** 1 (AuthContext)
- **Pantallas completadas:** 8 de ~15+ planificadas
- **Progreso estimado:** 70% (MVP funcional con gestión completa de citas, servicios y personal)
- **Líneas de código:** ~3,800 (frontend)
- **Build size:** ~375 KB (gzipped: 101 KB)

---

## 🎯 Próximos Pasos

### Inmediatos (Frontend)
1. ✅ Documentación completa para equipo backend
2. ✅ Calendario del trabajador (vistas semanal y mensual)
3. ✅ Dashboard del administrador con estadísticas y KPIs
4. ✅ Calendario del administrador (vistas hoy/semana/mes)
5. ✅ Editor de citas compartido y funcional
6. ✅ Mapa de calor de ocupación
7. ✅ Módulo de gestión de servicios (CRUD completo)
8. ✅ Módulo de gestión de personal (CRUD con horarios y especialidades)
9. ⏳ Implementar módulos de Clientes, Configuración
8. ⏳ Implementar más pantallas del trabajador (historial, perfil)
9. ⏳ Añadir vista de clientes

### Backend (Equipo Python)
1. Implementar API REST según `02_API_ENDPOINTS.md`
2. Migrar esquema a MySQL según `03_MIGRACION_BASE_DATOS.md`
3. Implementar autenticación JWT custom
4. Crear endpoints para citas (GET, POST, PATCH, DELETE)
5. Crear endpoints para servicios (GET, POST, PATCH, DELETE)
6. Crear endpoints para clientes (GET, POST, PATCH)
7. Crear endpoint de estadísticas `/stats/dashboard`
8. Implementar lógica de mapa de calor / ocupación

### Despliegue
1. Configurar VPS en Hostinger
2. Desplegar backend Python (FastAPI/Flask)
3. Desplegar frontend estático
4. Configurar MySQL
5. Configurar dominio y SSL

---

## 📞 Información de Contacto Técnico

**Frontend Actual:**
- Framework: React 18 + TypeScript
- Build: Vite 5.4
- Estilos: Tailwind CSS 3.4

**Backend Planificado:**
- Framework: Python (FastAPI recomendado)
- Base de datos: MySQL 8+
- Hosting: VPS Hostinger

---

## 📝 Notas Importantes para el Equipo Backend

1. **Mantener la misma estructura de respuestas:** El frontend espera estructuras JSON específicas (ver `02_API_ENDPOINTS.md`)

2. **Respetar los roles:** El sistema tiene roles estrictos que deben validarse en backend

3. **Mobile-First siempre:** Todas las respuestas deben optimizarse para móviles (datos mínimos necesarios)

4. **Colores semánticos:** El backend debe devolver estados que se mapeen al sistema de colores del frontend

5. **JWT custom:** Implementar sistema similar a Supabase pero custom con Python

---

**Documento vivo:** Este archivo se actualizará con cada nueva funcionalidad implementada.
