# Arquitectura del Sistema - Plataforma AMO
**Última actualización:** 25 de Noviembre de 2025
**Versión:** 1.0.0

---

## 📋 Visión General

AMO es una plataforma SaaS vertical para gestión de citas en negocios de servicios (peluquerías, clínicas, spas, etc.). Arquitectura moderna de 3 capas con enfoque mobile-first.

---

## 🏗️ Diagrama de Arquitectura

```
┌─────────────────────────────────────────────────────────────┐
│                      CAPA DE CLIENTES                        │
├─────────────────────────────────────────────────────────────┤
│                                                              │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐     │
│  │   Mobile     │  │   Tablet     │  │   Desktop    │     │
│  │   (PWA)      │  │   (PWA)      │  │   (Browser)  │     │
│  └──────────────┘  └──────────────┘  └──────────────┘     │
│                                                              │
│           React 18 + TypeScript + Tailwind CSS              │
│                    (Single Page App)                        │
│                                                              │
└────────────────────────┬────────────────────────────────────┘
                         │
                         │ HTTPS/JSON
                         │ (JWT Bearer Token)
                         ▼
┌─────────────────────────────────────────────────────────────┐
│                    CAPA DE API REST                          │
├─────────────────────────────────────────────────────────────┤
│                                                              │
│                 Python Backend (FastAPI)                     │
│                                                              │
│  ┌──────────────────────────────────────────────────────┐  │
│  │  Authentication   │  Business Logic  │  Validation   │  │
│  │    Middleware     │    Controllers   │    Layer      │  │
│  └──────────────────────────────────────────────────────┘  │
│                                                              │
│  Endpoints: /auth, /appointments, /clients, /services       │
│                                                              │
└────────────────────────┬────────────────────────────────────┘
                         │
                         │ SQL Queries
                         │ (Connection Pool)
                         ▼
┌─────────────────────────────────────────────────────────────┐
│                   CAPA DE DATOS                              │
├─────────────────────────────────────────────────────────────┤
│                                                              │
│                       MySQL 8+                               │
│                                                              │
│  Tablas: users, appointments, clients, services             │
│          refresh_tokens, business_settings                  │
│                                                              │
└─────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────┐
│                  INFRAESTRUCTURA (VPS)                       │
├─────────────────────────────────────────────────────────────┤
│                                                              │
│    ┌────────────┐   ┌────────────┐   ┌────────────┐       │
│    │   Nginx    │   │  Backend   │   │   MySQL    │       │
│    │  (Proxy)   │   │  (FastAPI) │   │  (Database)│       │
│    │    :80     │   │   :8000    │   │   :3306    │       │
│    └────────────┘   └────────────┘   └────────────┘       │
│                                                              │
│         Hostinger VPS - Ubuntu 22.04 LTS                    │
│              SSL/TLS - Let's Encrypt                        │
│                                                              │
└─────────────────────────────────────────────────────────────┘
```

---

## 🎯 Principios de Diseño

### 1. Mobile-First
- **Prioridad absoluta:** Diseño y optimización para dispositivos móviles
- **Progressive Web App (PWA):** Instalable, funciona offline
- **Touch-optimized:** Mínimo 48px para elementos interactivos

### 2. Separación de Responsabilidades
- **Frontend:** Presentación, UX, validación básica
- **Backend:** Lógica de negocio, validación robusta, seguridad
- **Base de datos:** Integridad de datos, constraints, triggers

### 3. Stateless Backend
- Sin sesiones en servidor
- JWT tokens para autenticación
- Escalabilidad horizontal sencilla

### 4. API-First
- Contrato bien definido (ver `02_API_ENDPOINTS.md`)
- Versionado de API
- Documentación OpenAPI/Swagger

---

## 🎨 Frontend (React SPA)

### Stack Tecnológico

```json
{
  "framework": "React 18.3.1",
  "language": "TypeScript 5.5.3",
  "bundler": "Vite 5.4.2",
  "styling": "Tailwind CSS 3.4.1",
  "icons": "Lucide React 0.344.0",
  "state": "React Context API",
  "http": "Fetch API (nativo)"
}
```

### Estructura de Carpetas

```
src/
├── components/          # Componentes de UI reutilizables
│   ├── Login.tsx
│   ├── WorkerHome.tsx
│   ├── WorkerCalendar.tsx
│   ├── AdminDashboard.tsx
│   ├── ClientPortal.tsx
│   └── shared/          # Componentes compartidos
│       ├── Button.tsx
│       ├── Card.tsx
│       ├── Modal.tsx
│       └── LoadingSpinner.tsx
├── contexts/            # React Context para estado global
│   ├── AuthContext.tsx
│   └── AppointmentContext.tsx
├── services/            # Lógica de comunicación con API
│   ├── api.ts           # Cliente HTTP configurado
│   ├── auth.service.ts
│   ├── appointments.service.ts
│   └── clients.service.ts
├── types/               # TypeScript interfaces
│   ├── user.types.ts
│   ├── appointment.types.ts
│   └── api.types.ts
├── utils/               # Funciones auxiliares
│   ├── formatters.ts    # Formateo de fechas, monedas
│   ├── validators.ts    # Validaciones de formularios
│   └── constants.ts     # Constantes de la app
├── hooks/               # Custom React Hooks
│   ├── useAuth.ts
│   ├── useAppointments.ts
│   └── useDebounce.ts
├── App.tsx              # Componente raíz + routing
├── main.tsx             # Entry point
└── index.css            # Estilos globales
```

### Flujo de Datos

```
Componente
    ↓ (usa)
Custom Hook (ej: useAuth)
    ↓ (consume)
Context API (AuthContext)
    ↓ (llama)
Service Layer (auth.service.ts)
    ↓ (hace fetch)
Backend API
```

### Gestión de Autenticación

```typescript
// services/api.ts
const API_BASE_URL = import.meta.env.VITE_API_URL;

async function fetchWithAuth(endpoint: string, options: RequestInit = {}) {
  const token = localStorage.getItem('access_token');

  const headers = {
    'Content-Type': 'application/json',
    ...(token && { Authorization: `Bearer ${token}` }),
    ...options.headers,
  };

  const response = await fetch(`${API_BASE_URL}${endpoint}`, {
    ...options,
    headers,
  });

  // Si 401, intentar renovar token
  if (response.status === 401) {
    const refreshed = await refreshAccessToken();
    if (refreshed) {
      // Reintentar request original
      return fetchWithAuth(endpoint, options);
    } else {
      // Logout y redirigir a login
      window.location.href = '/login';
    }
  }

  return response;
}
```

### Patrón de Carga de Datos

```typescript
// hooks/useAppointments.ts
export function useAppointments(workerId: string, date: string) {
  const [appointments, setAppointments] = useState<Appointment[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    async function fetchAppointments() {
      try {
        setLoading(true);
        const data = await appointmentsService.getWorkerToday(date);
        setAppointments(data);
      } catch (err) {
        setError('Error al cargar citas');
      } finally {
        setLoading(false);
      }
    }

    fetchAppointments();
  }, [workerId, date]);

  return { appointments, loading, error };
}
```

---

## ⚙️ Backend (Python API)

### Stack Tecnológico Recomendado

```python
{
  "framework": "FastAPI 0.104+",
  "orm": "SQLAlchemy 2.0+",
  "validation": "Pydantic 2.0+",
  "auth": "PyJWT + python-jose",
  "password": "passlib[bcrypt]",
  "database_driver": "aiomysql / mysql-connector-python",
  "server": "Uvicorn",
  "testing": "pytest + httpx"
}
```

### Estructura de Carpetas

```
backend/
├── app/
│   ├── main.py              # FastAPI app + routers
│   ├── config.py            # Configuración (env vars)
│   ├── database.py          # Conexión a MySQL
│   │
│   ├── models/              # SQLAlchemy models
│   │   ├── user.py
│   │   ├── appointment.py
│   │   ├── client.py
│   │   └── service.py
│   │
│   ├── schemas/             # Pydantic schemas (request/response)
│   │   ├── user.py
│   │   ├── appointment.py
│   │   └── auth.py
│   │
│   ├── routers/             # Endpoints agrupados
│   │   ├── auth.py          # POST /auth/login, /auth/refresh
│   │   ├── users.py         # GET /users/me, PATCH /users/me
│   │   ├── appointments.py  # CRUD de citas
│   │   ├── clients.py       # CRUD de clientes
│   │   └── services.py      # CRUD de servicios
│   │
│   ├── services/            # Lógica de negocio
│   │   ├── auth_service.py
│   │   ├── appointment_service.py
│   │   └── notification_service.py
│   │
│   ├── utils/               # Utilidades
│   │   ├── security.py      # Hash passwords, JWT
│   │   ├── dependencies.py  # Dependency injection
│   │   └── validators.py
│   │
│   └── middleware/          # Middleware custom
│       ├── auth.py          # Verificación JWT
│       ├── cors.py          # CORS headers
│       └── logging.py       # Request logging
│
├── tests/                   # Tests unitarios e integración
├── alembic/                 # Migraciones de base de datos
├── requirements.txt
├── .env.example
└── README.md
```

### Ejemplo de Endpoint (FastAPI)

```python
# routers/appointments.py
from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from app.utils.dependencies import get_current_user, get_db
from app.schemas.appointment import AppointmentResponse
from app.services import appointment_service

router = APIRouter(prefix="/appointments", tags=["appointments"])

@router.get("/worker/today", response_model=AppointmentResponse)
async def get_worker_appointments_today(
    date: str = None,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Obtiene las citas del trabajador para hoy"""

    # Validar que el usuario sea trabajador o admin
    if current_user.role not in ["worker", "admin"]:
        raise HTTPException(status_code=403, detail="Acceso denegado")

    # Llamar servicio de negocio
    appointments = await appointment_service.get_worker_appointments(
        db=db,
        worker_id=current_user.id,
        date=date or datetime.now().date()
    )

    return appointments
```

### Sistema de Autenticación JWT

```python
# utils/security.py
from datetime import datetime, timedelta
from jose import JWTError, jwt
from passlib.context import CryptContext

SECRET_KEY = os.getenv("JWT_SECRET_KEY")
ALGORITHM = "HS256"
ACCESS_TOKEN_EXPIRE_MINUTES = 60

pwd_context = CryptContext(schemes=["bcrypt"], deprecated="auto")

def verify_password(plain_password: str, hashed_password: str) -> bool:
    return pwd_context.verify(plain_password, hashed_password)

def hash_password(password: str) -> str:
    return pwd_context.hash(password)

def create_access_token(data: dict) -> str:
    to_encode = data.copy()
    expire = datetime.utcnow() + timedelta(minutes=ACCESS_TOKEN_EXPIRE_MINUTES)
    to_encode.update({"exp": expire, "iat": datetime.utcnow()})
    return jwt.encode(to_encode, SECRET_KEY, algorithm=ALGORITHM)

def verify_token(token: str) -> dict:
    try:
        payload = jwt.decode(token, SECRET_KEY, algorithms=[ALGORITHM])
        return payload
    except JWTError:
        raise HTTPException(status_code=401, detail="Token inválido")
```

### Middleware de Autenticación

```python
# utils/dependencies.py
from fastapi import Depends, HTTPException, status
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
from sqlalchemy.orm import Session

security = HTTPBearer()

async def get_current_user(
    credentials: HTTPAuthorizationCredentials = Depends(security),
    db: Session = Depends(get_db)
) -> User:
    """Extrae y valida el JWT token, retorna el usuario actual"""

    token = credentials.credentials
    payload = verify_token(token)

    user_id = payload.get("sub")
    if not user_id:
        raise HTTPException(status_code=401, detail="Token inválido")

    user = db.query(User).filter(User.id == user_id).first()
    if not user or not user.active:
        raise HTTPException(status_code=401, detail="Usuario no encontrado")

    return user
```

---

## 🗄️ Base de Datos (MySQL)

### Estrategia de Diseño

1. **Normalización:** 3ra forma normal (3NF)
2. **Constraints:** Foreign keys, checks, unique
3. **Índices:** Optimización de queries frecuentes
4. **Triggers:** Automatización de actualizaciones

### Diagrama Entidad-Relación Simplificado

```
┌──────────────┐         ┌──────────────┐         ┌──────────────┐
│    users     │         │    clients   │         │   services   │
├──────────────┤         ├──────────────┤         ├──────────────┤
│ id (PK)      │         │ id (PK)      │         │ id (PK)      │
│ email        │         │ user_id (FK) │         │ name         │
│ password_hash│         │ name         │         │ duration_min │
│ role         │◄───┐    │ email        │         │ price        │
│ full_name    │    │    │ phone        │         │ category     │
└──────────────┘    │    └──────────────┘         └──────────────┘
                    │           ▲                         ▲
                    │           │                         │
                    │           │ FK                      │ FK
                    │           │                         │
                    │    ┌──────────────────┐            │
                    └────│  appointments    │────────────┘
                         ├──────────────────┤
                         │ id (PK)          │
                         │ worker_id (FK)   │
                         │ client_id (FK)   │
                         │ service_id (FK)  │
                         │ date             │
                         │ start_time       │
                         │ end_time         │
                         │ status           │
                         └──────────────────┘
```

### Políticas de Integridad

```sql
-- Prevenir eliminación de usuarios con citas
ALTER TABLE appointments
ADD CONSTRAINT fk_worker
FOREIGN KEY (worker_id) REFERENCES users(id)
ON DELETE RESTRICT;

-- Prevenir eliminación de clientes con citas
ALTER TABLE appointments
ADD CONSTRAINT fk_client
FOREIGN KEY (client_id) REFERENCES clients(id)
ON DELETE RESTRICT;

-- Validar estados de cita
ALTER TABLE appointments
ADD CONSTRAINT chk_status
CHECK (status IN ('pending', 'confirmed', 'in_progress', 'completed', 'cancelled', 'no_show'));
```

---

## 🔐 Seguridad

### Capas de Seguridad

```
┌─────────────────────────────────────────────────────────┐
│ 1. HTTPS/TLS (Let's Encrypt)                            │
│    └─ Cifrado en tránsito                               │
└─────────────────────────────────────────────────────────┘
                         ↓
┌─────────────────────────────────────────────────────────┐
│ 2. JWT Bearer Token                                     │
│    └─ Autenticación stateless                           │
└─────────────────────────────────────────────────────────┘
                         ↓
┌─────────────────────────────────────────────────────────┐
│ 3. Role-Based Access Control (RBAC)                     │
│    └─ Permisos por rol (admin, worker, client)         │
└─────────────────────────────────────────────────────────┘
                         ↓
┌─────────────────────────────────────────────────────────┐
│ 4. Input Validation (Pydantic)                          │
│    └─ Prevención de inyección SQL, XSS                 │
└─────────────────────────────────────────────────────────┘
                         ↓
┌─────────────────────────────────────────────────────────┐
│ 5. Database Constraints + Triggers                      │
│    └─ Integridad de datos                               │
└─────────────────────────────────────────────────────────┘
```

### Buenas Prácticas Implementadas

1. **Passwords:**
   - Bcrypt hash con salt (nunca texto plano)
   - Política de contraseñas fuertes (8+ caracteres)

2. **Tokens:**
   - JWT firmado con secret key
   - Expiración corta (1 hora)
   - Refresh tokens para renovación

3. **API:**
   - CORS configurado correctamente
   - Rate limiting (100 req/min)
   - Input sanitization

4. **Base de datos:**
   - Prepared statements (prevención SQL injection)
   - Usuario con permisos mínimos
   - Backups automáticos diarios

---

## 🚀 Despliegue

### Configuración VPS Hostinger

```
Servidor: Ubuntu 22.04 LTS
RAM: 4GB (mínimo recomendado)
Disco: 50GB SSD
Dominio: amo.tu-dominio.com
```

### Stack de Producción

```
┌─────────────────────────────────────────┐
│ Nginx (Puerto 80/443)                   │
│  - Reverse proxy                        │
│  - SSL termination (Let's Encrypt)      │
│  - Servir archivos estáticos frontend   │
│  - Balanceo de carga (futuro)           │
└────────────┬────────────────────────────┘
             │
             ├─► /           → Frontend (archivos estáticos)
             ├─► /api/v1/*   → Backend (proxy a :8000)
             └─► /.well-known/→ SSL challenge
```

### Variables de Entorno

```bash
# Backend (.env)
DATABASE_URL=mysql://amo_user:password@localhost:3306/amo
JWT_SECRET_KEY=tu-secret-key-muy-seguro-de-256-bits
JWT_ALGORITHM=HS256
JWT_EXPIRE_MINUTES=60
ENVIRONMENT=production
CORS_ORIGINS=https://amo.tu-dominio.com

# Frontend (.env.production)
VITE_API_URL=https://amo.tu-dominio.com/api/v1
```

---

## 📊 Monitoreo y Logs

### Logs del Backend

```python
# main.py
import logging
from fastapi import FastAPI, Request
import time

logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(name)s - %(levelname)s - %(message)s',
    handlers=[
        logging.FileHandler('/var/log/amo/backend.log'),
        logging.StreamHandler()
    ]
)

@app.middleware("http")
async def log_requests(request: Request, call_next):
    start_time = time.time()
    response = await call_next(request)
    duration = time.time() - start_time

    logger.info(
        f"{request.method} {request.url.path} "
        f"- Status: {response.status_code} "
        f"- Duration: {duration:.2f}s"
    )

    return response
```

### Métricas a Monitorear

- Tiempo de respuesta de API (< 200ms objetivo)
- Tasa de errores (< 1% objetivo)
- Uso de CPU y RAM del VPS
- Espacio en disco (base de datos)
- Conexiones concurrentes a MySQL

---

## 🔄 Flujos de Trabajo Clave

### Flujo de Login

```
1. Usuario ingresa email/password en frontend
2. Frontend → POST /api/v1/auth/login
3. Backend verifica credenciales en MySQL
4. Backend genera JWT access token + refresh token
5. Backend retorna tokens + datos de usuario
6. Frontend guarda tokens en localStorage
7. Frontend redirige según rol del usuario
```

### Flujo de Carga de Citas del Trabajador

```
1. WorkerHome se monta (useEffect)
2. Frontend → GET /api/v1/appointments/worker/today
   Headers: Authorization: Bearer <token>
3. Backend verifica JWT token
4. Backend obtiene user_id del token
5. Backend consulta MySQL:
   SELECT * FROM appointments
   WHERE worker_id = ? AND date = ?
6. Backend retorna JSON con citas
7. Frontend renderiza mega-tarjeta + lista
```

### Flujo de Visualización de Calendario

```
1. Usuario clickea botón de calendario en WorkerHome
2. Frontend muestra WorkerCalendar (vista semanal por defecto)
3. Frontend → GET /api/v1/appointments/worker/week?start_date=2025-11-25
   Headers: Authorization: Bearer <token>
4. Backend verifica JWT token
5. Backend consulta citas de la semana:
   SELECT * FROM appointments
   WHERE worker_id = ? AND date BETWEEN ? AND ?
6. Backend retorna array de días con sus citas
7. Frontend renderiza vista semanal con tarjetas por día
8. Si usuario cambia a vista mensual:
   - Frontend → GET /api/v1/appointments/worker/month?year=2025&month=11
   - Backend retorna todas las citas del mes
   - Frontend renderiza calendario en cuadrícula 7x6
   - Click en día abre modal con citas del día
```

### Flujo de Completar Cita

```
1. Trabajador presiona botón "Finalizar"
2. Frontend → PATCH /api/v1/appointments/{id}/complete
3. Backend verifica permisos (worker solo sus citas)
4. Backend actualiza status = 'completed'
5. Backend ejecuta trigger:
   - Incrementa total_appointments del cliente
   - Suma al total_spent del cliente
6. Backend retorna cita actualizada
7. Frontend actualiza UI (quita de lista actual)
```

---

## 🎯 Decisiones Arquitectónicas Clave

### ¿Por qué FastAPI?
- **Performance:** Asíncrono (asyncio/await)
- **Validación:** Pydantic integrado
- **Documentación:** OpenAPI/Swagger automático
- **Type hints:** Máxima seguridad en tipado

### ¿Por qué MySQL sobre PostgreSQL?
- **Requisito del proyecto:** VPS Hostinger con MySQL
- **Simplicidad:** Setup más sencillo en VPS
- **Soporte:** Hosting típicamente mejor soporte para MySQL

### ¿Por qué JWT stateless vs sessions?
- **Escalabilidad:** Sin estado compartido entre instancias
- **Mobile-friendly:** Tokens portables entre dispositivos
- **API-first:** Diseño REST puro

### ¿Por qué no microservicios?
- **Complejidad innecesaria:** Aplicación de tamaño medio
- **Monolito modular:** Suficiente con separación por routers
- **Costos:** Un solo VPS es suficiente

---

## 📈 Escalabilidad Futura

### Fase 1: Vertical (Actual)
- 1 VPS Hostinger
- 1 instancia Backend
- 1 instancia MySQL

### Fase 2: Horizontal
- Load balancer (Nginx)
- 2-3 instancias Backend
- MySQL master-replica

### Fase 3: Optimización
- Redis para caché
- CDN para assets estáticos
- Separar base de datos a servidor dedicado

---

## 🧪 Testing

### Frontend
```bash
# Unit tests (componentes)
vitest run

# E2E tests
playwright test
```

### Backend
```bash
# Unit tests
pytest tests/unit/

# Integration tests
pytest tests/integration/

# Coverage
pytest --cov=app tests/
```

---

## 📚 Referencias

- [FastAPI Documentation](https://fastapi.tiangolo.com/)
- [React Documentation](https://react.dev/)
- [MySQL 8.0 Reference Manual](https://dev.mysql.com/doc/refman/8.0/en/)
- [JWT Best Practices](https://tools.ietf.org/html/rfc8725)

---

**Documento vivo:** Se actualizará conforme evolucione la arquitectura del sistema.
