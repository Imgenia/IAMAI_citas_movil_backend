# Estado Actual - Integración con Supabase
**Fecha:** 26 de Noviembre de 2025
**Versión:** 0.8.0

---

## 📊 Resumen Ejecutivo

El frontend está completamente funcional y conectado a Supabase (PostgreSQL) para gestión completa del sistema: servicios, personal, clientes, citas, conversaciones y configuración del negocio. Cuando el backend Python+MySQL esté listo, solo se necesitará cambiar las llamadas de `supabase.from()` a `fetch('/api/...')` y migrar los datos.

---

## 🗄️ Tablas Implementadas en Supabase

**Estado General:** ✅ 8 tablas operativas con 39 registros de datos reales
**RLS:** ✅ Habilitado en todas las tablas
**Migraciones:** 10 migraciones aplicadas

### 1. profiles (Auth)
**Estado:** ✅ Operativa con 2 usuarios
**Uso:** Autenticación y roles de usuario

```typescript
interface Profile {
  id: string;              // UUID, FK a auth.users
  email: string;
  role: 'admin' | 'worker';
  full_name: string;
  created_at: string;
  updated_at: string;
}
```

**Datos actuales:** 2 usuarios
- 1 admin: admin@amo.com (Miguel Ángel Torres)
- 1 worker: worker@amo.com (Carlos Rodríguez)

---

### 2. services
**Estado:** ✅ Operativa con 9 servicios (8 activos + 1 inactivo)
**Integración:** ✅ Conectada con ServicesManager.tsx

```typescript
interface Service {
  id: string;              // UUID
  name: string;
  description: string;
  duration: number;        // minutos
  price: number;           // numeric
  category: string;
  active: boolean;
  created_at: string;
  updated_at: string;
}
```

**Datos actuales:** 9 servicios
1. Corte Clásico - 30min - 15€ (Corte)
2. Corte y Peinado - 45min - 25€ (Corte)
3. Tinte Completo - 90min - 45€ (Coloración)
4. Mechas - 120min - 65€ (Coloración)
5. Barba y Perfilado - 20min - 10€ (Barba)
6. Alisado Japonés - 180min - 120€ (Tratamiento)
7. Peinado Especial - 60min - 35€ (Peinado)
8. Permanente - 150min - 80€ (Tratamiento) - **INACTIVO**

**Categorías:**
- Corte (azul)
- Coloración (morado)
- Tratamiento (verde)
- Barba (naranja)
- Peinado (rosa)
- Otros (gris)

**Políticas RLS:**
- SELECT: Todos los usuarios autenticados
- INSERT/UPDATE/DELETE: Solo administradores

---

### 3. workers
**Estado:** ✅ Operativa con 2 trabajadores
**Integración:** ✅ Conectada con TeamManager.tsx

```typescript
interface Worker {
  id: string;              // UUID, FK a auth.users
  name: string;
  email: string;           // UNIQUE
  phone: string;
  role: 'admin' | 'worker';
  service_ids: string[];   // Array de UUIDs de servicios
  schedule: {
    monday: DaySchedule;
    tuesday: DaySchedule;
    // ... resto de días
  };
  active: boolean;
  hire_date: string;       // DATE
  created_at: string;
  updated_at: string;
}

interface DaySchedule {
  active: boolean;
  shifts: Array<{
    start: string;         // HH:MM
    end: string;           // HH:MM
  }>;
}
```

**Datos actuales (2 trabajadores):**

**1. Miguel Ángel Torres (Admin)**
- Email: admin@amo.com
- Teléfono: +34 600 555 666
- Servicios: Corte Clásico, Corte y Peinado, Alisado Japonés, Permanente
- Horario: L-V 9:00-20:00 (1 turno), S 9:00-15:00 (1 turno)
- Activo desde: 10/06/2022

**2. Carlos Rodríguez (Worker)**
- Email: worker@amo.com
- Teléfono: +34 600 333 444
- Servicios: Corte Clásico, Barba y Perfilado
- Horario: L-V 10:00-19:00 (1 turno)
- Activo desde: 20/03/2023

**Estructura de Horarios con Múltiples Turnos:**

El sistema permite múltiples turnos por día (horarios partidos):

```json
{
  "monday": {
    "active": true,
    "shifts": [
      { "start": "09:00", "end": "13:00" },
      { "start": "16:00", "end": "20:00" }
    ]
  }
}
```

**Políticas RLS:**
- SELECT: Todos los usuarios autenticados
- INSERT/UPDATE/DELETE: Solo administradores

---

### 4. clients
**Estado:** ✅ Operativa con 5 clientes
**Integración:** ✅ Conectada con ClientsManager.tsx

```typescript
interface Client {
  id: string;
  name: string;
  phone: string;
  email: string;
  address: string;
  telegram_username: string;
  telegram_id: string;
  client_type: 'nuevo' | 'ocasional' | 'recurrente' | 'vip';
  preferred_worker_id: string;
  preferred_channel: 'whatsapp' | 'telegram' | 'phone' | 'app';
  notes: string;
  total_appointments: number;
  completed_appointments: number;
  total_revenue: number;
  last_visit_date: string;
  active: boolean;
  created_at: string;
  updated_at: string;
}
```

**Datos actuales:** 5 clientes con diferentes tipos y canales

**Tipos de cliente:**
- nuevo (recién registrado)
- ocasional (1-5 citas)
- recurrente (6+ citas)
- vip (cliente especial)

**Políticas RLS:**
- SELECT: Todos los usuarios autenticados
- INSERT/UPDATE/DELETE: Solo administradores

---

### 5. appointments
**Estado:** ✅ Operativa con 9 citas activas
**Integración:** ✅ Conectada con AdminCalendar.tsx, WorkerCalendar.tsx

```typescript
interface Appointment {
  id: string;
  client_id: string;
  service_id: string;
  worker_id: string;
  appointment_date: string;  // DATE
  start_time: string;        // TIME
  end_time: string;          // TIME
  status: 'pending' | 'confirmed' | 'completed' | 'cancelled';
  assignment_mode: 'automatic' | 'manual';
  channel: 'presencial' | 'telefono' | 'whatsapp' | 'telegram' | 'app' | 'otro';
  internal_notes: string;
  cancellation_reason: string;
  cancelled_at: string;
  created_at: string;
  updated_at: string;
}
```

**Datos actuales:** 9 citas en diferentes estados
**Índices optimizados:** Por fecha, trabajador, cliente

**Políticas RLS:**
- SELECT: Todos los usuarios autenticados
- INSERT/UPDATE: Administradores y trabajadores asignados
- DELETE: Solo administradores

---

### 6. conversations
**Estado:** ✅ Operativa con 3 conversaciones
**Integración:** ✅ Conectada con ConversationsManager.tsx

```typescript
interface Conversation {
  id: string;
  client_id: string;
  channel: 'whatsapp' | 'telegram' | 'email' | 'app';
  status: 'active' | 'resolved' | 'archived';
  last_message_at: string;
  sentiment: 'positive' | 'neutral' | 'negative';
  last_intent: string;
  created_at: string;
  updated_at: string;
}
```

**Datos actuales:** 3 conversaciones activas con clientes

**Políticas RLS:**
- SELECT: Todos los usuarios autenticados
- INSERT/UPDATE: Administradores
- DELETE: Solo administradores

---

### 7. messages
**Estado:** ✅ Operativa con 8 mensajes
**Integración:** ✅ Conectada con ConversationsManager.tsx

```typescript
interface Message {
  id: string;
  conversation_id: string;
  sender_type: 'client' | 'iamai';
  content: string;
  sentiment: 'positive' | 'neutral' | 'negative';
  intent: string;
  metadata: object;
  sent_at: string;
  created_at: string;
}
```

**Datos actuales:** 8 mensajes en conversaciones

**Políticas RLS:**
- SELECT: Todos los usuarios autenticados
- INSERT: Sistema y administradores
- DELETE: Solo administradores

---

### 8. business_settings
**Estado:** ✅ Operativa con 1 configuración
**Integración:** ✅ Conectada con SettingsManager.tsx

```typescript
interface BusinessSettings {
  id: string;
  business_name: string;
  email: string;
  phone: string;
  website: string;
  address: string;
  description: string;
  schedule: {
    [day: string]: {
      active: boolean;
      shifts: Array<{ start: string; end: string }>;
    };
  };
  cancellation_hours: number;
  cancellation_unit: 'minutes' | 'hours' | 'days';
  appointment_flow: 'automatic' | 'manual';
  notifications: {
    whatsapp: object;
    app: object;
  };
  created_at: string;
  updated_at: string;
}
```

**Datos actuales:** 1 configuración del negocio con horarios y notificaciones

**Políticas RLS:**
- SELECT: Todos los usuarios autenticados
- UPDATE: Solo administradores
- INSERT/DELETE: Bloqueado (solo debe existir 1 registro)

---

## 🔌 Componentes Frontend Conectados

### ServicesManager.tsx
**Ubicación:** `src/components/ServicesManager.tsx`

**Operaciones implementadas:**
- ✅ **loadServices()** - SELECT all services ordenados por nombre
- ✅ **handleSaveService()** - INSERT nuevo o UPDATE existente
- ✅ **handleDeleteService()** - DELETE con confirmación
- ✅ **handleToggleActive()** - UPDATE campo active

**Código de ejemplo:**
```typescript
const loadServices = async () => {
  const { data, error } = await supabase
    .from('services')
    .select('*')
    .order('name');

  if (error) throw error;
  setServices(data || []);
};
```

---

### TeamManager.tsx
**Ubicación:** `src/components/TeamManager.tsx`

**Operaciones implementadas:**
- ✅ **loadData()** - SELECT workers y services en paralelo
- ✅ **handleSaveWorker()** - UPDATE trabajador con servicios y horarios
- ✅ **handleDeleteWorker()** - DELETE con confirmación
- ✅ **handleToggleActive()** - UPDATE campo active

**Características especiales:**
- Carga servicios activos para selector
- Muestra servicios asignados con badges de color
- Editor de horarios con múltiples turnos por día
- Validación: cada día puede tener N turnos
- Botón "+ Turno" para agregar turnos adicionales

**Código de ejemplo:**
```typescript
const loadData = async () => {
  const [workersResult, servicesResult] = await Promise.all([
    supabase.from('workers').select('*').order('name'),
    supabase.from('services')
      .select('id, name, category, duration, price')
      .eq('active', true)
      .order('name'),
  ]);

  setWorkers(workersResult.data || []);
  setServices(servicesResult.data || []);
};
```

---

## 🔄 Migraciones Supabase Aplicadas

**Archivo:** `supabase/migrations/`

1. `20251125175027_create_profiles_table.sql`
   - Tabla profiles inicial
   - Trigger para auto-creación desde auth.users

2. `20251125200317_fix_rls_policies.sql`
   - Políticas RLS para profiles

3. `20251125200336_simplify_admin_policy.sql`
   - Simplificación de políticas admin

4. `20251126092744_create_services_table.sql`
   - Tabla services con categorías
   - RLS por rol
   - 8 servicios de ejemplo insertados

5. `20251126092809_create_workers_table.sql`
   - Tabla workers vinculada a users
   - Campo specialties (legacy)
   - Horario semanal JSONB

6. `20251126094606_update_workers_service_ids.sql`
   - Agregada columna service_ids (uuid[])
   - Índice GIN para búsquedas
   - Migración de datos existentes

7. `(ejecutado vía SQL)` - Migración a múltiples turnos
   - Cambio de schedule de `{start, end}` a `{shifts: [{start, end}]}`
   - Actualización de datos existentes

---

## 📈 Ventajas de la Implementación Actual

### 1. Datos Reales
- ✅ Ya no son datos mock
- ✅ Persistencia real en base de datos
- ✅ Cambios se reflejan inmediatamente

### 2. Estructura Probada
- ✅ Esquema de base de datos validado
- ✅ Interfaces TypeScript definidas
- ✅ Lógica de negocio funcionando

### 3. Migración Sencilla
- ✅ Misma estructura JSON en respuestas
- ✅ Solo cambiar `supabase.from()` por `fetch()`
- ✅ Backend puede replicar exactamente la estructura

---

## 🎯 Próximos Pasos para Backend

### 1. Replicar Esquema en MySQL

```sql
-- Tabla services (igual estructura)
CREATE TABLE services (
  id CHAR(36) PRIMARY KEY DEFAULT (UUID()),
  name VARCHAR(255) NOT NULL,
  description TEXT,
  duration INT NOT NULL,
  price DECIMAL(10, 2) NOT NULL,
  category VARCHAR(100),
  active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Tabla workers (misma estructura)
CREATE TABLE workers (
  id CHAR(36) PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  email VARCHAR(255) UNIQUE NOT NULL,
  phone VARCHAR(20),
  role ENUM('admin', 'worker') NOT NULL,
  service_ids JSON,  -- Array de UUIDs
  schedule JSON,     -- Horario con múltiples turnos
  active BOOLEAN NOT NULL DEFAULT TRUE,
  hire_date DATE,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (id) REFERENCES users(id)
);
```

### 2. Migrar Datos Existentes

**Script Python de migración:**
```python
import mysql.connector
from supabase import create_client

# Conectar a ambas bases de datos
supabase = create_client(SUPABASE_URL, SUPABASE_KEY)
mysql_conn = mysql.connector.connect(...)

# Migrar servicios
services = supabase.table('services').select('*').execute()
for service in services.data:
    cursor.execute("""
        INSERT INTO services (id, name, description, duration,
                             price, category, active)
        VALUES (%s, %s, %s, %s, %s, %s, %s)
    """, (service['id'], service['name'], ...))

# Migrar trabajadores
workers = supabase.table('workers').select('*').execute()
for worker in workers.data:
    cursor.execute("""
        INSERT INTO workers (id, name, email, phone, role,
                            service_ids, schedule, active, hire_date)
        VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s)
    """, (worker['id'], worker['name'], ...,
          json.dumps(worker['service_ids']),
          json.dumps(worker['schedule']), ...))

mysql_conn.commit()
```

### 3. Implementar Endpoints

**GET /services**
```python
@router.get("/services")
async def get_services(db: Session = Depends(get_db)):
    services = db.query(Service).order_by(Service.name).all()
    return services
```

**GET /workers**
```python
@router.get("/workers")
async def get_workers(db: Session = Depends(get_db)):
    workers = db.query(Worker).order_by(Worker.name).all()
    return workers
```

**PATCH /services/:id**
```python
@router.patch("/services/{service_id}")
async def update_service(
    service_id: str,
    service_update: ServiceUpdate,
    db: Session = Depends(get_db)
):
    service = db.query(Service).filter(Service.id == service_id).first()
    if not service:
        raise HTTPException(status_code=404)

    for key, value in service_update.dict(exclude_unset=True).items():
        setattr(service, key, value)

    db.commit()
    return service
```

### 4. Actualizar Frontend

**Cambiar de Supabase a API:**
```typescript
// ANTES (Supabase)
const { data, error } = await supabase
  .from('services')
  .select('*')
  .order('name');

// DESPUÉS (Backend API)
const response = await fetch('/api/v1/services', {
  headers: {
    'Authorization': `Bearer ${token}`
  }
});
const data = await response.json();
```

---

## 🔐 Consideraciones de Seguridad

### RLS en Supabase (actual)
- Automático mediante políticas
- Frontend puede llamar directo a Supabase
- Token de Supabase incluye rol

### Backend Python (futuro)
- Validación manual en cada endpoint
- Verificar rol desde JWT
- Ejemplo:
```python
if current_user.role != 'admin':
    raise HTTPException(status_code=403, detail="Solo administradores")
```

---

## 📊 Métricas Actuales

**Base de Datos Supabase:**
- 3 tablas operativas
- 12 registros totales (2 users + 8 services + 2 workers)
- 7 migraciones aplicadas
- RLS habilitado en todas las tablas

**Frontend:**
- 2 componentes conectados a DB real
- 0 datos mock en servicios/personal
- 100% funcional con Supabase

---

## ✅ Validación de Migración

**Checklist para verificar migración exitosa:**

- [ ] Todos los servicios migrados (8)
- [ ] Todos los trabajadores migrados (2)
- [ ] Relaciones service_ids preservadas
- [ ] Horarios con múltiples turnos funcionando
- [ ] Categorías de servicios correctas
- [ ] Estados activo/inactivo preservados
- [ ] Frontend conectado a nuevo backend
- [ ] CRUD completo funcional
- [ ] RLS/permisos funcionando

---

**Última actualización:** 26 de Noviembre de 2025
**Próxima revisión:** Cuando inicie desarrollo del backend Python
