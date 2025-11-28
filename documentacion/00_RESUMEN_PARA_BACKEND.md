# Resumen Ejecutivo para Equipo Backend
**Fecha:** 26 de Noviembre de 2025
**Frontend Version:** 0.7.0 (MVP + Gestión Completa)
**Estado:** ✅ Listo para integración con backend

---

## 🎯 Objetivo

El frontend de la plataforma AMO está completamente funcional con datos mock. El equipo backend debe implementar una API REST en Python que reemplace los datos estáticos por datos reales desde una base de datos MySQL.

---

## 📋 Lo Que Ya Está Hecho (Frontend)

### ✅ Pantallas Implementadas:
1. **Login** - Autenticación con Supabase (debe migrarse)
2. **Dashboard Trabajador** - Vista de citas del día con acciones
3. **Calendario Trabajador** - Vistas semanal y mensual
4. **Dashboard Administrador** - KPIs, métricas y mapa de calor
5. **Calendario Administrador** - Vistas hoy/semana/mes con navegación
6. **Editor de Citas** - Formulario completo para crear/editar/eliminar
7. **Gestión de Servicios** - CRUD completo conectado a Supabase
8. **Gestión de Personal** - CRUD completo conectado a Supabase

### ✅ Funcionalidades Clave:
- Sistema de autenticación completo (temporal en Supabase)
- Gestión completa de citas con estados (confirmada, pendiente, completada, cancelada)
- Mapa de calor de ocupación con 3 contextos temporales (hoy, semana, mes)
- Editor de citas con validación y confirmación
- Navegación temporal (día a día, semana a semana, mes a mes)
- 57+ citas de ejemplo distribuidas en el mes
- **NUEVO:** Gestión completa de servicios (8 servicios activos en base de datos)
- **NUEVO:** Gestión completa de personal (2 trabajadores con horarios y servicios asignados)
- **NUEVO:** Integración real con Supabase para servicios y workers
- **NUEVO:** Horarios con múltiples turnos por día para trabajadores
- Sistema de colores semánticos consistente
- Mobile-first responsive design

---

## 🔧 Lo Que Necesita el Backend

### 1. Sistema de Autenticación
**Reemplazar:** Supabase Auth
**Con:** JWT custom en Python

**Endpoints Requeridos:**
- `POST /auth/login` - Login con email/password
- `POST /auth/refresh` - Renovar token
- `POST /auth/logout` - Cerrar sesión
- `GET /users/me` - Obtener perfil del usuario

**Ver:** `documentacion/02_API_ENDPOINTS.md` sección "Autenticación"

---

### 2. Gestión de Citas (CRÍTICO)

El frontend consume estos endpoints en múltiples componentes:

#### Para Trabajadores:
```
GET /appointments/worker/today?date={fecha}
GET /appointments/worker/week?start_date={fecha}
GET /appointments/worker/month?year={año}&month={mes}
```

#### Para Administradores:
```
GET /appointments/admin/all?view={day|week|month}&date={fecha}
GET /stats/occupancy?view={today|week|month}&date={fecha}
```

#### Acciones sobre Citas:
```
GET /appointments/:id
POST /appointments
PATCH /appointments/:id
DELETE /appointments/:id
PATCH /appointments/:id/start
PATCH /appointments/:id/complete
PATCH /appointments/:id/cancel
```

**Ver:** `documentacion/02_API_ENDPOINTS.md` sección "Citas"

---

### 3. Estadísticas del Dashboard

**Endpoint Principal:**
```
GET /stats/dashboard?start_date={fecha}&end_date={fecha}
```

**Debe devolver:**
- Total de citas por estado (completadas, pendientes, canceladas)
- Ingresos totales y ticket medio
- Estadísticas de clientes (total, nuevos, recurrentes)
- Top 5 servicios más populares
- Información del equipo (trabajadores activos)

**Ver:** `documentacion/02_API_ENDPOINTS.md` sección "Estadísticas"

---

### 4. Mapa de Calor / Ocupación

**Endpoint:**
```
GET /stats/occupancy?view={today|week|month}&date={fecha}
```

**Debe calcular:**
- Saturación de cada franja horaria (0-100%)
- Citas simultáneas por hora/bloque
- Distribución por bloques (Mañana/Tarde/Noche) para semana y mes

**Lógica de Saturación:**
- Basada en capacidad total del negocio vs citas programadas
- Ejemplo: 5 trabajadores x 60 min = 300 min disponibles por hora
- Si hay 240 min ocupados = 80% saturación

**Ver:** `documentacion/02_API_ENDPOINTS.md` sección "Estadísticas" > "GET /stats/occupancy"

---

## 🗄️ Base de Datos

### Tablas Ya Implementadas en Supabase (PostgreSQL):

#### 1. profiles
```sql
- id (UUID PK, FK a auth.users)
- email (text)
- role (enum: 'admin', 'worker')
- full_name (text)
- created_at, updated_at
```

#### 2. services ✅ IMPLEMENTADA
```sql
- id (UUID PK)
- name (text)
- description (text)
- duration (integer) - minutos
- price (numeric)
- category (text)
- active (boolean)
- created_at, updated_at
```

#### 3. workers ✅ IMPLEMENTADA
```sql
- id (UUID PK, FK a auth.users)
- name (text)
- email (text, unique)
- phone (text)
- role (enum: 'admin', 'worker')
- service_ids (uuid[]) - array de servicios que realiza
- schedule (jsonb) - horario semanal con múltiples turnos
- active (boolean)
- hire_date (date)
- created_at, updated_at
```

### Tablas Principales Necesarias en MySQL:

#### 1. users
```sql
- id (UUID PK)
- email (UNIQUE)
- password_hash
- role (enum: 'admin', 'worker', 'client')
- full_name
- phone
- avatar_url
- created_at, updated_at
```

#### 2. appointments
```sql
- id (UUID PK)
- worker_id (FK -> users)
- client_id (FK -> clients)
- service_id (FK -> services)
- date (DATE)
- start_time (TIME)
- end_time (TIME)
- duration_minutes (INT)
- status (enum: 'pending', 'confirmed', 'in_progress', 'completed', 'cancelled')
- notes (TEXT)
- actual_price (DECIMAL)
- created_at, updated_at, completed_at, cancelled_at
```

#### 3. clients
```sql
- id (UUID PK)
- name
- email (UNIQUE)
- phone
- notes
- total_appointments (INT)
- total_spent (DECIMAL)
- created_at, updated_at
```

#### 4. services (ya existe en Supabase, migrar a MySQL)
```sql
- id (UUID PK)
- name
- description
- duration (INT) - minutos
- price (DECIMAL)
- category
- active (BOOLEAN)
- created_at, updated_at

NOTA: Ya hay 8 servicios en producción en Supabase
```

#### 5. workers (ya existe en Supabase, migrar a MySQL)
```sql
- id (UUID PK, FK a users)
- name
- email (UNIQUE)
- phone
- role (enum: 'admin', 'worker')
- service_ids (JSON) - array de UUIDs de servicios
- schedule (JSON) - horario con múltiples turnos por día
- active (BOOLEAN)
- hire_date (DATE)
- created_at, updated_at

NOTA: Ya hay 2 trabajadores configurados con servicios asignados
```

**Ver:** `documentacion/03_MIGRACION_BASE_DATOS.md` para esquema completo

---

## 📡 Formato de Respuestas (Ejemplos)

### GET /appointments/worker/today
```json
{
  "date": "2025-11-26",
  "total": 5,
  "current": {
    "id": "apt-001",
    "client": {
      "name": "María García",
      "phone": "+34 600 111 222"
    },
    "service": {
      "name": "Corte y Peinado",
      "duration_minutes": 45,
      "price": "35.00"
    },
    "start_time": "14:30:00",
    "status": "in_progress"
  },
  "upcoming": [
    {
      "id": "apt-002",
      "client": { "name": "Juan Pérez" },
      "service": { "name": "Corte", "price": "25.00" },
      "start_time": "15:30:00",
      "status": "pending"
    }
  ]
}
```

### GET /stats/dashboard
```json
{
  "period": {
    "start": "2025-11-01",
    "end": "2025-11-25"
  },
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
  "top_services": [
    {
      "service_name": "Corte y Peinado",
      "count": 85,
      "revenue": "2975.00"
    }
  ]
}
```

**Ver más ejemplos en:** `documentacion/02_API_ENDPOINTS.md`

---

## 🔒 Seguridad y Permisos

### Roles del Sistema:
- **admin**: Acceso total (gestión completa)
- **worker**: Ver sus propias citas, iniciar/completar/cancelar
- **client**: Ver sus propias reservas (futuro)

### Validación en Backend:
1. Todos los endpoints (excepto login) requieren `Authorization: Bearer <token>`
2. Validar rol en JWT antes de procesar request
3. Workers solo acceden a sus propias citas
4. Admins pueden ver/modificar todo

### Rate Limiting Recomendado:
- General: 100 requests/minuto por IP
- Auth: 5 intentos de login cada 15 minutos

**Ver:** `documentacion/02_API_ENDPOINTS.md` sección "Permisos por Rol"

---

## 🎨 Sistema de Estados y Colores

El frontend usa un sistema semántico de colores que el backend debe respetar:

| Estado | Color | Uso |
|--------|-------|-----|
| `confirmed` | Verde (#10B981) | Cita confirmada |
| `pending` | Amarillo (#F59E0B) | Pendiente de confirmar |
| `completed` | Azul (#2563EB) | Cita finalizada |
| `cancelled` | Rojo (#EF4444) | Cita cancelada |
| `in_progress` | Verde brillante | Cita en curso |

**Importante:** El backend debe devolver estos estados exactos en el campo `status`.

---

## 📦 Stack Tecnológico

### Frontend (Ya implementado):
- React 18 + TypeScript
- Vite (build tool)
- Tailwind CSS
- Lucide React (iconos)
- Supabase Client (temporal, debe eliminarse)

### Backend (Por implementar):
- **Framework:** Python con FastAPI (recomendado) o Flask
- **Base de Datos:** MySQL 8+
- **Auth:** JWT con PyJWT o similar
- **ORM:** SQLAlchemy o Tortoise ORM
- **Hosting:** VPS en Hostinger

---

## 🚀 Prioridades de Implementación

### Fase 1 (CRÍTICO - Semana 1):
1. Sistema de autenticación JWT
2. Tabla users con roles
3. CRUD completo de appointments
4. Endpoints básicos de trabajador:
   - `GET /appointments/worker/today`
   - `PATCH /appointments/:id/start`
   - `PATCH /appointments/:id/complete`

### Fase 2 (ALTA - Semana 2):
1. Endpoints de calendario trabajador
2. Tabla clients
3. Tabla services
4. Endpoint de estadísticas básicas
5. Endpoint de mapa de calor

### Fase 3 (MEDIA - Semana 3):
1. Calendario administrador completo
2. CRUD de servicios
3. CRUD de clientes
4. Estadísticas avanzadas

### Fase 3 (COMPLETADA ✅):
1. ✅ Módulo de gestión de servicios (CRUD completo)
2. ✅ Módulo de gestión de personal (CRUD completo)
3. ✅ Integración real con base de datos (Supabase)
4. ✅ Horarios flexibles con múltiples turnos
5. ✅ Vinculación trabajadores-servicios

### Fase 4 (BAJA - Futuro):
1. Módulos de gestión de clientes
2. Sistema de notificaciones
3. Vista de clientes (reservas online)
4. Reportes avanzados

---

## 📞 Puntos de Contacto

### Documentos Clave:
1. **`01_ESTADO_ACTUAL.md`** - Estado completo del frontend
2. **`02_API_ENDPOINTS.md`** - ⭐ Especificación COMPLETA de todos los endpoints
3. **`03_MIGRACION_BASE_DATOS.md`** - Esquema de base de datos MySQL
4. **`04_ARQUITECTURA.md`** - Arquitectura del sistema
5. **`05_PLAN_DESPLIEGUE.md`** - Plan de despliegue en Hostinger

### Estructura del Proyecto:
- Frontend: `src/components/` (7 componentes React)
- Documentación: `documentacion/` (5 documentos técnicos)
- Build: `dist/` (archivos estáticos para desplegar)

---

## ✅ Checklist para el Backend

**📊 Estado Actual:** Frontend funcional con Supabase (PostgreSQL)
**🎯 Objetivo:** Migrar a backend Python + MySQL manteniendo misma estructura

### Fase 1: Setup
- [ ] Configurar proyecto Python con FastAPI
- [ ] Configurar conexión a MySQL
- [ ] Crear esquema de base de datos (ver `03_MIGRACION_BASE_DATOS.md`)
- [ ] **Migrar tablas existentes:** services, workers, profiles
- [ ] **Migrar datos:** 8 servicios + 2 trabajadores desde Supabase

### Fase 2: Autenticación
- [ ] Implementar sistema JWT custom
- [ ] Implementar endpoints de autenticación
- [ ] Migrar usuarios existentes (preservar roles)

### Fase 3: Servicios y Personal
- [ ] ✅ **Frontend ya implementado** - Solo falta backend
- [ ] Implementar CRUD de services (GET, POST, PATCH, DELETE)
- [ ] Implementar CRUD de workers (GET, POST, PATCH, DELETE)
- [ ] Soportar horarios con múltiples turnos (JSON)
- [ ] Soportar relación workers-services (array de IDs)

### Fase 4: Citas
- [ ] Implementar CRUD de appointments
- [ ] Implementar endpoints de trabajador
- [ ] Implementar endpoints de administrador

### Fase 5: Estadísticas
- [ ] Implementar endpoint de estadísticas
- [ ] Implementar endpoint de mapa de calor

### Fase 6: Deployment
- [ ] Configurar CORS para frontend
- [ ] Implementar rate limiting
- [ ] Documentar API con Swagger/OpenAPI
- [ ] Testing de endpoints críticos
- [ ] Desplegar en VPS Hostinger

---

## 🎯 Objetivo Final

**Frontend + Backend integrados** = Plataforma AMO funcional lista para producción.

El frontend está 100% listo. Solo necesita que el backend implemente los endpoints documentados y devuelva las estructuras JSON especificadas.

**¡Todo está documentado! Revisa `02_API_ENDPOINTS.md` para los detalles completos.**

---

**Documento creado:** 26 de Noviembre de 2025
**Próxima revisión:** Cuando backend inicie desarrollo
