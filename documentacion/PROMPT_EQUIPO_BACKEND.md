# 🎯 Prompt para Equipo Backend - Plataforma AMO

**Fecha:** 26 de Noviembre de 2025
**Estado:** Frontend 100% funcional con Supabase → Migración a Backend Python + MySQL

---

## 🌟 ¿De Dónde Viene Este Proyecto?

### Historia del Proyecto

La Plataforma AMO es un **sistema de gestión de citas para negocios de servicios** (peluquerías, clínicas, spas) que nació de la necesidad de optimizar la experiencia tanto del personal como de los clientes.

**Evolución del proyecto:**

```
Fase 1: Diseño UX/UI (4 documentos de requisitos y diseño)
   ↓
Fase 2: Frontend MVP con React + TypeScript + Supabase
   ↓
Fase 3: Base de datos funcional en Supabase (PostgreSQL)
   ↓
Fase 4: Frontend completo + 8 tablas operativas + RLS
   ↓
Fase 5 (ACTUAL): Migración a Backend Python + MySQL ← ESTÁS AQUÍ
```

### Estado Actual

**✅ YA TENEMOS:**
- Frontend 100% funcional en React + TypeScript
- 8 componentes completos (Login, dashboards, calendarios, gestores)
- Base de datos operativa en Supabase con 8 tablas y 39 registros reales
- Autenticación funcionando (JWT con Supabase)
- Sistema de permisos (RLS) configurado
- Diseño mobile-first completamente implementado
- Edge Function para crear trabajadores

**🎯 LO QUE NECESITAMOS:**
- Backend Python (FastAPI recomendado) que replique la funcionalidad de Supabase
- Base de datos MySQL con el mismo esquema que Supabase
- API REST que el frontend pueda consumir SIN CAMBIOS
- Sistema de autenticación JWT custom (reemplazar Supabase Auth)

---

## 🎨 Filosofía del Proyecto

### Principios Fundamentales

1. **Mobile-First Absoluto**
   - Todo se diseña primero para móvil
   - Touch targets mínimo 48px
   - Zona del pulgar para acciones críticas

2. **Información Compleja, Interacción Simple**
   - Mucha data visible, pocas acciones necesarias
   - Mega-tarjetas para citas activas (60% de la pantalla)
   - Sistema de colores semántico (verde/amarillo/rojo/azul)

3. **Roles Bien Definidos**
   - **Admin:** Ve todo, gestiona todo
   - **Worker:** Ve solo sus citas, acciones limitadas
   - **Client:** (futuro) Ve sus reservas, reserva online

4. **Real-time First**
   - Todo debe reflejar el estado actual
   - Sin recargas manuales
   - Actualizaciones automáticas

---

## 🗄️ Estado Actual de la Base de Datos

### Tablas Ya Implementadas en Supabase (PostgreSQL)

**IMPORTANTE:** Estas tablas ya están operativas con datos reales. Tu trabajo es replicarlas en MySQL.

#### 1. `profiles` - Usuarios y Autenticación
```sql
CREATE TABLE profiles (
  id uuid PRIMARY KEY REFERENCES auth.users(id),
  email text NOT NULL,
  role text NOT NULL CHECK (role IN ('admin', 'worker')),
  full_name text,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);
```
**Datos:** 2 usuarios (1 admin, 1 worker)

#### 2. `services` - Catálogo de Servicios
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
**Datos:** 9 servicios (corte, tinte, mechas, alisado, etc.)
**Categorías:** Corte, Coloración, Tratamiento, Barba, Peinado, Otros

#### 3. `workers` - Personal y Horarios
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
**Datos:** 2 trabajadores con horarios complejos (múltiples turnos por día)
**Características especiales:**
- `service_ids`: Array de UUIDs de servicios que realiza
- `schedule`: JSON con horario semanal, formato:
```json
{
  "monday": {
    "active": true,
    "shifts": [
      {"start": "09:00", "end": "14:00"},
      {"start": "16:00", "end": "20:00"}
    ]
  },
  ...
}
```

#### 4. `clients` - Base de Clientes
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
**Datos:** 5 clientes con diferentes tipos y canales

#### 5. `appointments` - Citas y Reservas
```sql
CREATE TABLE appointments (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  client_id uuid REFERENCES clients(id),
  service_id uuid REFERENCES services(id),
  worker_id uuid REFERENCES workers(id),
  appointment_date date NOT NULL,
  start_time time NOT NULL,
  end_time time NOT NULL,
  status text DEFAULT 'pending' CHECK (status IN ('pending', 'confirmed', 'in-progress', 'completed', 'cancelled', 'no-show')),
  assignment_mode text DEFAULT 'automatic',
  channel text CHECK (channel IN ('presencial', 'telefono', 'whatsapp', 'telegram', 'app', 'otro')),
  internal_notes text,
  cancellation_reason text,
  cancelled_at timestamptz,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);
```
**Datos:** 9 citas activas
**Índices optimizados:**
```sql
CREATE INDEX appointments_date_idx ON appointments(appointment_date);
CREATE INDEX appointments_worker_idx ON appointments(worker_id);
CREATE INDEX appointments_client_idx ON appointments(client_id);
CREATE INDEX appointments_status_idx ON appointments(status);
```

#### 6-8. Tablas de Conversaciones
- `conversations` (3 registros)
- `messages` (8 registros)
- `business_settings` (1 registro)

**Ver documento completo:** `03_MIGRACION_BASE_DATOS.md`

---

## 🎯 Tu Misión

### Objetivo Principal

**Crear un backend Python que replique EXACTAMENTE la funcionalidad de Supabase, manteniendo la misma estructura de datos y endpoints.**

El frontend ya está diseñado para consumir una API REST. Solo necesita que cambies la URL base de:
```
https://xxx.supabase.co
```
a:
```
https://tu-dominio.com/api/v1
```

### Requisitos Críticos

1. **Mantener Estructura de Datos**
   - ⚠️ Las tablas deben tener exactamente las mismas columnas
   - ⚠️ Los tipos de datos deben ser compatibles (UUID, JSON, etc.)
   - ⚠️ Las relaciones FK deben preservarse

2. **Respetar Formato JSON**
   - ⚠️ El frontend espera estructuras específicas
   - ⚠️ Nombres de campos deben coincidir EXACTAMENTE
   - ⚠️ Fechas en formato ISO 8601
   - ⚠️ Horas en formato 24h (HH:MM:SS)

3. **Sistema de Permisos**
   - ⚠️ Workers solo ven SUS citas
   - ⚠️ Admins ven TODO
   - ⚠️ Validación en BACKEND, no confiar en frontend

4. **Autenticación JWT**
   - ⚠️ Token en header: `Authorization: Bearer <token>`
   - ⚠️ Payload debe incluir: `user_id`, `email`, `role`
   - ⚠️ Expiración: 1 hora (access token)
   - ⚠️ Refresh token para renovación

---

## 📡 Endpoints Críticos

### 1. Autenticación (Reemplazar Supabase Auth)

```
POST /api/v1/auth/login
Body: { "email": "admin@amo.com", "password": "..." }
Response: {
  "access_token": "eyJ...",
  "refresh_token": "eyJ...",
  "user": {
    "id": "uuid",
    "email": "admin@amo.com",
    "role": "admin",
    "full_name": "Administrador"
  }
}
```

### 2. Citas del Trabajador (Dashboard)

```
GET /api/v1/appointments/worker/today?date=2025-11-26
Headers: Authorization: Bearer <token>

Response: {
  "date": "2025-11-26",
  "total": 5,
  "appointments": [
    {
      "id": "uuid",
      "clientName": "María García",
      "service": "Corte y Peinado",
      "time": "14:30",
      "duration": 45,
      "status": "pending",
      "price": 35.00
    },
    ...
  ]
}
```

### 3. Estadísticas del Admin

```
GET /api/v1/stats/dashboard?start_date=2025-11-01&end_date=2025-11-25
Headers: Authorization: Bearer <token>

Response: {
  "appointments": {
    "total": 320,
    "completed": 285,
    "cancelled": 15,
    "pending": 20,
    "completion_rate": 89.1
  },
  "revenue": {
    "total": "11250.00",
    "average_per_appointment": "39.47"
  },
  "top_services": [...],
  "clients": {...}
}
```

### 4. CRUD de Servicios

```
GET    /api/v1/services
POST   /api/v1/services
PATCH  /api/v1/services/:id
DELETE /api/v1/services/:id
```

### 5. CRUD de Workers

```
GET    /api/v1/workers
POST   /api/v1/workers
PATCH  /api/v1/workers/:id
DELETE /api/v1/workers/:id
```

**Ver especificación completa:** `02_API_ENDPOINTS.md`

---

## 🔧 Stack Tecnológico Recomendado

```python
{
  "framework": "FastAPI 0.104+",        # Asíncrono, rápido, OpenAPI
  "orm": "SQLAlchemy 2.0+",             # ORM robusto
  "validation": "Pydantic 2.0+",        # Validación de datos
  "auth": "PyJWT + python-jose",        # JWT tokens
  "password": "passlib[bcrypt]",        # Hash passwords
  "database": "aiomysql",               # Driver async MySQL
  "server": "Uvicorn",                  # ASGI server
  "testing": "pytest + httpx"           # Tests
}
```

---

## 📂 Estructura de Proyecto Recomendada

```
backend/
├── app/
│   ├── main.py              # FastAPI app
│   ├── config.py            # Variables de entorno
│   ├── database.py          # Conexión MySQL
│   │
│   ├── models/              # SQLAlchemy models
│   │   ├── user.py
│   │   ├── appointment.py
│   │   ├── client.py
│   │   ├── service.py
│   │   └── worker.py
│   │
│   ├── schemas/             # Pydantic schemas
│   │   ├── auth.py
│   │   ├── appointment.py
│   │   ├── service.py
│   │   └── worker.py
│   │
│   ├── routers/             # Endpoints
│   │   ├── auth.py
│   │   ├── appointments.py
│   │   ├── services.py
│   │   ├── workers.py
│   │   ├── clients.py
│   │   └── stats.py
│   │
│   ├── services/            # Lógica de negocio
│   │   ├── auth_service.py
│   │   ├── appointment_service.py
│   │   └── stats_service.py
│   │
│   └── utils/               # Utilidades
│       ├── security.py      # JWT, passwords
│       ├── dependencies.py  # DI para auth
│       └── validators.py
│
├── alembic/                 # Migraciones
├── tests/                   # Tests
├── requirements.txt
├── .env.example
└── README.md
```

---

## 🚀 Fases de Implementación

### Fase 1 (Semana 1) - MVP Backend

**Prioridad CRÍTICA:**

1. ✅ Setup proyecto FastAPI
2. ✅ Conexión a MySQL
3. ✅ Crear esquema de base de datos completo
4. ✅ Migrar datos de Supabase a MySQL
5. ✅ Sistema de autenticación JWT
6. ✅ Endpoints básicos:
   - `POST /auth/login`
   - `POST /auth/refresh`
   - `GET /users/me`
   - `GET /appointments/worker/today`

**Objetivo:** Login funcionando + Dashboard trabajador operativo

---

### Fase 2 (Semana 2) - CRUD Completo

**Prioridad ALTA:**

1. ✅ Endpoints de citas (GET, POST, PATCH, DELETE)
2. ✅ Endpoints de servicios (CRUD completo)
3. ✅ Endpoints de workers (CRUD completo)
4. ✅ Validación de permisos por rol
5. ✅ Estadísticas básicas

**Objetivo:** Frontend completamente funcional con backend Python

---

### Fase 3 (Semana 3) - Funcionalidades Avanzadas

**Prioridad MEDIA:**

1. ✅ Mapa de calor / ocupación
2. ✅ Calendario trabajador (semana/mes)
3. ✅ Calendario admin (día/semana/mes)
4. ✅ CRUD de clientes
5. ✅ Gestión de conversaciones

**Objetivo:** Todas las pantallas del frontend funcionando

---

### Fase 4 (Semana 4) - Despliegue

**Prioridad MEDIA:**

1. ✅ Configurar VPS Hostinger
2. ✅ Desplegar backend con Uvicorn + Nginx
3. ✅ Configurar MySQL en producción
4. ✅ Migrar datos finales
5. ✅ SSL con Let's Encrypt
6. ✅ Testing de integración

**Objetivo:** Aplicación en producción

---

## 📚 Documentación Completa

### Orden de Lectura Recomendado

1. **Este documento** (PROMPT_EQUIPO_BACKEND.md) - Visión general y contexto
2. **`02_API_ENDPOINTS.md`** ⭐ - Especificación completa de todos los endpoints
3. **`03_MIGRACION_BASE_DATOS.md`** - Esquema de MySQL completo
4. **`04_ARQUITECTURA.md`** - Arquitectura del sistema
5. **`07_ESTADO_SUPABASE_ACTUAL.md`** - Estado actual con Supabase
6. **`06_GUIA_INTEGRACION.md`** - Cómo integrar con el frontend

---

## 💡 Claves Fundamentales

### 1. El Frontend Ya Está Listo

No necesitas tocar el frontend. Solo cambiarás la URL base de Supabase a tu API.

```typescript
// ANTES (Supabase)
const { data } = await supabase
  .from('appointments')
  .select('*')
  .eq('worker_id', userId);

// DESPUÉS (Tu API)
const response = await fetch('/api/v1/appointments/worker/today', {
  headers: { 'Authorization': `Bearer ${token}` }
});
const data = await response.json();
```

### 2. Datos Reales Ya Existen

No inventes datos. Migra desde Supabase:
- 2 usuarios (admin + worker)
- 9 servicios
- 2 trabajadores
- 5 clientes
- 9 citas activas

**Script de migración:** Ver `03_MIGRACION_BASE_DATOS.md` sección "Exportar datos"

### 3. Seguridad es No-Negociable

```python
# ✅ CORRECTO
@router.get("/appointments/worker/today")
async def get_appointments(
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    # Verificar que es worker o admin
    if current_user.role not in ["worker", "admin"]:
        raise HTTPException(403, "Forbidden")

    # Solo sus citas
    appointments = db.query(Appointment)\
        .filter(Appointment.worker_id == current_user.id)\
        .all()

    return appointments

# ❌ INCORRECTO
@router.get("/appointments/worker/today")
async def get_appointments(worker_id: str, db: Session = Depends(get_db)):
    # NO verificar permisos = FALLO DE SEGURIDAD
    appointments = db.query(Appointment)\
        .filter(Appointment.worker_id == worker_id)\
        .all()
    return appointments
```

### 4. Mantener Formato JSON Exacto

El frontend espera estructuras específicas. No cambies nombres de campos:

```json
// ✅ CORRECTO
{
  "clientName": "María García",
  "service": "Corte y Peinado"
}

// ❌ INCORRECTO
{
  "client_name": "María García",  // Snake case != frontend
  "service_name": "Corte y Peinado"
}
```

---

## ⚠️ Errores Comunes a Evitar

### 1. No Validar Permisos
```python
# ❌ MAL: Confiar en el frontend
worker_id = request.query_params.get('worker_id')

# ✅ BIEN: Obtener del JWT
worker_id = current_user.id
```

### 2. No Manejar Errores
```python
# ❌ MAL: Dejar que explote
user = db.query(User).filter(User.email == email).first()
password_valid = verify_password(password, user.password_hash)

# ✅ BIEN: Validar antes
user = db.query(User).filter(User.email == email).first()
if not user:
    raise HTTPException(401, "Credenciales inválidas")
if not verify_password(password, user.password_hash):
    raise HTTPException(401, "Credenciales inválidas")
```

### 3. Devolver Passwords
```python
# ❌ MAL: Exponer password hash
return user

# ✅ BIEN: Usar Pydantic schema sin password
return UserResponse.from_orm(user)
```

### 4. No Usar Transacciones
```python
# ❌ MAL: Sin transaction
appointment.status = 'completed'
db.commit()
client.total_appointments += 1
db.commit()

# ✅ BIEN: Transaction atómica
try:
    appointment.status = 'completed'
    client.total_appointments += 1
    client.total_revenue += appointment.price
    db.commit()
except:
    db.rollback()
    raise
```

---

## 🎯 Checklist de Implementación

### Setup Inicial
- [ ] Crear proyecto FastAPI
- [ ] Configurar conexión MySQL
- [ ] Crear todas las tablas en MySQL
- [ ] Migrar datos desde Supabase (2 users, 9 services, 2 workers, etc.)
- [ ] Verificar integridad referencial

### Autenticación
- [ ] Implementar hash de passwords (bcrypt)
- [ ] Implementar generación de JWT tokens
- [ ] Implementar refresh token
- [ ] Middleware de autenticación
- [ ] Dependency `get_current_user`

### Endpoints Core
- [ ] `POST /auth/login`
- [ ] `POST /auth/refresh`
- [ ] `GET /users/me`
- [ ] `GET /appointments/worker/today`
- [ ] `GET /appointments/worker/week`
- [ ] `GET /appointments/worker/month`

### Endpoints Admin
- [ ] `GET /stats/dashboard`
- [ ] `GET /stats/occupancy`
- [ ] `GET /appointments/admin/all`
- [ ] `POST /appointments`
- [ ] `PATCH /appointments/:id`
- [ ] `DELETE /appointments/:id`

### CRUD Completo
- [ ] Services (GET, POST, PATCH, DELETE)
- [ ] Workers (GET, POST, PATCH, DELETE)
- [ ] Clients (GET, POST, PATCH)
- [ ] Appointments (GET, POST, PATCH, DELETE)

### Validación y Seguridad
- [ ] Validación de permisos por rol
- [ ] Rate limiting
- [ ] CORS configurado
- [ ] Input sanitization
- [ ] SQL injection prevention (prepared statements)

### Testing
- [ ] Tests de autenticación
- [ ] Tests de endpoints críticos
- [ ] Tests de permisos
- [ ] Tests de integración

### Documentación
- [ ] Swagger/OpenAPI automático
- [ ] README con instrucciones de setup
- [ ] Variables de entorno documentadas

### Despliegue
- [ ] Configurar VPS Hostinger
- [ ] Instalar Python 3.11+
- [ ] Instalar MySQL 8+
- [ ] Configurar Nginx reverse proxy
- [ ] SSL con Let's Encrypt
- [ ] Deploy backend
- [ ] Migración de datos final

---

## 🆘 Recursos y Soporte

### Documentación Técnica
- `02_API_ENDPOINTS.md` - Especificación completa de API
- `03_MIGRACION_BASE_DATOS.md` - Esquema de MySQL
- `04_ARQUITECTURA.md` - Arquitectura del sistema
- `06_GUIA_INTEGRACION.md` - Integración frontend-backend

### Ejemplos de Código
Ver `06_GUIA_INTEGRACION.md` para ejemplos completos de:
- Sistema de autenticación
- Endpoints con FastAPI
- Modelos SQLAlchemy
- Schemas Pydantic

### Datos de Prueba
```bash
# Exportar desde Supabase (ver 03_MIGRACION_BASE_DATOS.md)
supabase db dump > backup.sql

# Importar a MySQL
mysql -u amo_user -p amo_db < converted_backup.sql
```

---

## 🎓 Contexto del Negocio

### ¿Qué hace la Plataforma AMO?

AMO es un **sistema de gestión de citas** diseñado para negocios de servicios personales (peluquerías, clínicas estéticas, spas, etc.).

### Problema que Resuelve

1. **Para el Negocio:**
   - Gestión caótica de citas (papel, WhatsApp, llamadas)
   - Pérdida de información de clientes
   - No hay métricas ni KPIs
   - Overbooking o huecos vacíos

2. **Para los Trabajadores:**
   - No saben qué citas tienen
   - Información dispersa
   - Mucho tiempo perdido en coordinación

3. **Para los Clientes:**
   - Tienen que llamar para reservar
   - No saben disponibilidad
   - Reciben recordatorios tardíos o no los reciben

### Solución de AMO

- **Dashboard del Trabajador:** Ve sus citas del día en tiempo real
- **Dashboard del Admin:** Métricas, estadísticas, gestión completa
- **Calendario Inteligente:** Ocupación visual, mapa de calor
- **Gestión de Servicios:** Catálogo completo con precios y duraciones
- **Gestión de Personal:** Horarios flexibles, múltiples turnos
- **(Futuro)** Portal de Clientes: Reservas online 24/7

---

## 🚀 ¡Adelante!

**Tu misión es clara:**

1. Leer `02_API_ENDPOINTS.md` (30 minutos)
2. Crear proyecto FastAPI (1 hora)
3. Migrar esquema a MySQL (2 horas)
4. Implementar autenticación (4 horas)
5. Implementar endpoints críticos (1 semana)

**El frontend está esperando por ti. ¡Vamos!** 💪

---

**Última actualización:** 26 de Noviembre de 2025
**Próxima revisión:** Cuando el backend esté operativo
