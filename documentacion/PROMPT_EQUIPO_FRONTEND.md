# 🎨 Prompt para Equipo Frontend - Plataforma AMO

**Fecha:** 26 de Noviembre de 2025
**Estado:** Frontend 100% funcional → Integración con Backend Python en progreso

---

## 🌟 ¿De Dónde Viene Este Proyecto?

### Historia del Proyecto

La Plataforma AMO es un **sistema de gestión de citas para negocios de servicios** (peluquerías, clínicas, spas) con obsesión por la experiencia de usuario mobile-first.

**Evolución del proyecto:**

```
Fase 1: Diseño UX/UI exhaustivo (4 documentos de requisitos y diseño)
   ↓
Fase 2: Prototipo funcional con React + TypeScript
   ↓
Fase 3: MVP con Supabase (backend temporal)
   ↓
Fase 4: Frontend completo (8 componentes + base de datos real)
   ↓
Fase 5 (ACTUAL): Integración con Backend Python + MySQL ← ESTÁS AQUÍ
```

### Estado Actual

**✅ YA TENEMOS:**
- **Frontend 100% funcional** en React 18 + TypeScript 5.5
- **8 componentes principales** completamente implementados
- **Base de datos operativa** con Supabase (PostgreSQL)
- **39 registros reales** distribuidos en 8 tablas
- **Autenticación funcionando** (JWT con Supabase Auth)
- **Diseño mobile-first** completamente pulido
- **Sistema de permisos** (RLS) configurado

**🎯 LO QUE VIENE:**
- Backend Python (FastAPI) que reemplazará Supabase
- Base de datos MySQL (misma estructura que Supabase)
- Integración con API REST Python
- Sin cambios en la UI (solo en la capa de datos)

---

## 🎨 Filosofía de Diseño

### Principios Fundamentales

1. **Mobile-First Absoluto**
   ```
   Diseñamos para:
   1. iPhone (375px)
   2. iPad (768px)
   3. Desktop (1024px+)
   ```
   - Touch targets mínimo 48px
   - Zona del pulgar para acciones críticas
   - Sin hover states (solo estados activos)

2. **Información Compleja, Interacción Simple**
   - Mucha información visible sin scroll innecesario
   - Pocas acciones por pantalla
   - Jerarquía visual clara con colores y tamaños

3. **Sistema de Colores Semántico**
   ```css
   Verde (#10B981)  → Confirmada, En curso, Éxito
   Amarillo (#F59E0B) → Pendiente, Advertencia
   Rojo (#EF4444)   → Cancelada, Error
   Azul (#2563EB)   → Completada, Primario
   Gris (#6B7280)   → Neutral, Deshabilitado
   ```

4. **Mega-Tarjetas para Información Crítica**
   - Cita activa ocupa 60% de la pantalla
   - Gradientes para destacar estados
   - Iconografía clara (Lucide React)

---

## 🗂️ Estructura del Proyecto

### Componentes Principales (Ya Implementados)

```
src/components/
├── Login.tsx                # Pantalla de login
├── WorkerHome.tsx           # Dashboard del trabajador
├── WorkerCalendar.tsx       # Calendario trabajador (semana/mes)
├── AdminDashboard.tsx       # Dashboard admin (KPIs + mapa calor)
├── AdminCalendar.tsx        # Calendario admin (día/semana/mes)
├── AppointmentEditor.tsx    # Editor de citas (compartido)
├── ServicesManager.tsx      # Gestión de servicios (CRUD)
├── TeamManager.tsx          # Gestión de personal (CRUD)
└── ConversationsManager.tsx # Gestión de conversaciones (CRUD)
```

### Arquitectura de Datos

```
Componente
    ↓ (usa)
Custom Hook (ej: useAuth)
    ↓ (consume)
Context API (AuthContext)
    ↓ (llama)
Supabase Client (TEMPORAL)
    ↓ (se reemplazará por)
Service Layer → Backend Python API
```

---

## 📊 Componentes Detallados

### 1. WorkerHome (Dashboard del Trabajador)

**Pantalla principal para trabajadores**

**Características:**
- ✅ Mega-tarjeta central (60% pantalla) con cita activa
- ✅ Lista de próximas citas con scroll
- ✅ Botones de acción en zona del pulgar
- ✅ Header con nombre, fecha y botón logout
- ✅ Navegación a calendario

**Flujo:**
```
1. Worker hace login
   ↓
2. WorkerHome carga sus citas del día
   ↓
3. Muestra cita "in-progress" en mega-tarjeta
   ↓
4. Muestra próximas citas en lista
   ↓
5. Botones: Finalizar / Cancelar / Iniciar Siguiente
```

**Estados de citas:**
- `pending` → Amarillo (pendiente)
- `confirmed` → Verde (confirmada, cliente llegó)
- `in-progress` → Azul brillante (en curso)
- `completed` → Gris (finalizada)
- `cancelled` → Rojo (cancelada)
- `no-show` → Rojo (cliente no se presentó)

**Datos que consume:**
```typescript
interface Appointment {
  id: string;
  clientName: string;
  service: string;
  time: string;        // "14:30"
  duration: number;    // 45 (minutos)
  status: 'pending' | 'confirmed' | 'in-progress' | 'completed' | 'cancelled';
  price: number;       // 35.00
}
```

---

### 2. WorkerCalendar (Calendario del Trabajador)

**Vista semanal y mensual de citas**

**Características:**
- ✅ Vista semanal (por defecto): 7 días verticales con todas las citas
- ✅ Vista mensual: Cuadrícula 7x6 con hasta 2 citas visibles por día
- ✅ Navegación con flechas (semana a semana / mes a mes)
- ✅ Día actual destacado con borde azul
- ✅ Modal de detalle al hacer click en día (vista mensual)
- ✅ Botón para volver a "Mi Jornada"

**Toggle entre vistas:**
```tsx
<button onClick={() => setViewMode(viewMode === 'week' ? 'month' : 'week')}>
  {viewMode === 'week' ? <LayoutGrid /> : <List />}
</button>
```

**Datos que consume:**
```typescript
// Vista semanal
GET /api/v1/appointments/worker/week?start_date=2025-11-25

// Vista mensual
GET /api/v1/appointments/worker/month?year=2025&month=11
```

---

### 3. AdminDashboard (Dashboard del Administrador)

**Centro de mando con KPIs y mapa de calor**

**Características:**
- ✅ Selector de contexto temporal (Hoy / Semana / Mes)
- ✅ Carrusel de KPIs con scroll horizontal
- ✅ Mapa de calor de ocupación (3 vistas)
- ✅ Toggle Densidad / Calendario
- ✅ Bottom sheet con detalle de citas al hacer click
- ✅ Editor de citas (modal)

**KPIs Implementados:**
1. **Ingresos Reales** - Total generado con objetivo y progreso
2. **Carga de Trabajo** - Porcentaje de ocupación
3. **Volumen de Citas** - Confirmadas vs pendientes
4. **Ticket Medio** - Ingreso promedio por cita
5. **Canal TOP** - Canal de reserva más usado
6. **Tasa de Conversión** - % de citas completadas

**Mapa de Calor:**
- **Vista Hoy:** Franjas horarias (8:00-21:00) con saturación % y citas simultáneas
- **Vista Semana:** 7 días x 3 bloques (Mañana/Tarde/Noche)
- **Vista Mes:** Promedio de todos los días

**Sistema de colores:**
```css
Gris (#E5E7EB)    → 0-19% saturación
Azul (#93C5FD)    → 20-39%
Amarillo (#FCD34D) → 40-59%
Naranja (#FDBA74) → 60-79%
Rojo (#FCA5A5)    → 80-100%
```

**Datos que consume:**
```typescript
GET /api/v1/stats/dashboard?start_date=2025-11-01&end_date=2025-11-25
GET /api/v1/stats/occupancy?view=today&date=2025-11-26
```

---

### 4. AdminCalendar (Calendario del Administrador)

**Gestión completa de citas con 3 vistas**

**Características:**
- ✅ Vista HOY: Lista de citas del día seleccionado + navegación día a día
- ✅ Vista SEMANA: 7 tarjetas verticales con todas las citas
- ✅ Vista MES: Cuadrícula calendario con indicadores de citas
- ✅ Modal de detalle con toda la información
- ✅ Botón "Nueva Cita" en las 3 vistas
- ✅ Editor de citas (AppointmentEditor)

**Vista HOY:**
- Navegación: Flechas izquierda/derecha cambian de día
- Título: "Lunes, 25 Nov 2025"
- Lista: Todas las citas del día con hora, cliente, servicio, trabajador

**Vista SEMANA:**
- Navegación: Semana a semana
- Título: "Semana del 25 Nov"
- 7 tarjetas: Una por día con todas las citas
- Día actual: Borde azul + badge "HOY"

**Vista MES:**
- Navegación: Mes a mes
- Título: "Noviembre 2025"
- Cuadrícula 7x6: Todos los días del mes
- Días con citas: Hasta 3 puntos (1 punto = 1 cita, max 3)
- Días de otros meses: Gris claro

**Datos que consume:**
```typescript
GET /api/v1/appointments/admin/all?view=day&date=2025-11-26
GET /api/v1/appointments/admin/all?view=week&start_date=2025-11-25
GET /api/v1/appointments/admin/all?view=month&year=2025&month=11
```

---

### 5. ServicesManager (Gestión de Servicios)

**CRUD completo de servicios**

**Características:**
- ✅ Lista de servicios con filtros
- ✅ Filtro por categoría (Corte, Coloración, Tratamiento, etc.)
- ✅ Toggle mostrar/ocultar inactivos
- ✅ Editor de servicios (modal)
- ✅ Activar/desactivar servicios
- ✅ Eliminar con confirmación

**Categorías:**
```typescript
const categories = [
  { name: 'Todos', color: 'gray' },
  { name: 'Corte', color: 'blue' },
  { name: 'Coloración', color: 'purple' },
  { name: 'Tratamiento', color: 'green' },
  { name: 'Barba', color: 'orange' },
  { name: 'Peinado', color: 'pink' },
  { name: 'Otros', color: 'gray' }
];
```

**Datos que consume:**
```typescript
GET    /api/v1/services
POST   /api/v1/services
PATCH  /api/v1/services/:id
DELETE /api/v1/services/:id
```

---

### 6. TeamManager (Gestión de Personal)

**CRUD completo de trabajadores**

**Características:**
- ✅ Lista de trabajadores con estado
- ✅ Filtro: Activos / Inactivos / Todos
- ✅ Editor de trabajadores (modal)
- ✅ Configuración de horarios semanales
- ✅ Múltiples turnos por día
- ✅ Asignación de servicios
- ✅ Roles (Admin / Worker)

**Horario semanal:**
```typescript
schedule: {
  monday: {
    active: true,
    shifts: [
      { start: "09:00", end: "14:00" },
      { start: "16:00", end: "20:00" }
    ]
  },
  ...
}
```

**Datos que consume:**
```typescript
GET    /api/v1/workers
POST   /api/v1/workers
PATCH  /api/v1/workers/:id
DELETE /api/v1/workers/:id
```

---

## 🔄 Integración con Backend Python

### Cambios Necesarios

**ANTES (Supabase):**
```typescript
import { supabase } from '../lib/supabase';

const { data, error } = await supabase
  .from('appointments')
  .select('*')
  .eq('worker_id', userId)
  .eq('date', today);
```

**DESPUÉS (Backend Python):**
```typescript
import { api } from '../services/api';

const response = await api.get('/appointments/worker/today', {
  params: { date: today }
});
const data = response.data;
```

### Capa de Servicios (Service Layer)

**Crear:** `src/services/`

```typescript
// src/services/api.ts
const API_BASE_URL = import.meta.env.VITE_API_URL;

export async function fetchWithAuth(endpoint: string, options: RequestInit = {}) {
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

  if (response.status === 401) {
    // Intentar refresh token
    const refreshed = await refreshAccessToken();
    if (refreshed) {
      return fetchWithAuth(endpoint, options);
    } else {
      window.location.href = '/login';
    }
  }

  if (!response.ok) {
    throw new Error(`HTTP ${response.status}: ${await response.text()}`);
  }

  return response.json();
}
```

```typescript
// src/services/appointments.service.ts
export const appointmentsService = {
  async getWorkerToday(date?: string) {
    return fetchWithAuth(`/appointments/worker/today?date=${date || new Date().toISOString().split('T')[0]}`);
  },

  async startAppointment(id: string) {
    return fetchWithAuth(`/appointments/${id}/start`, {
      method: 'PATCH'
    });
  },

  async completeAppointment(id: string) {
    return fetchWithAuth(`/appointments/${id}/complete`, {
      method: 'PATCH'
    });
  },

  // ... más métodos
};
```

### AuthContext Actualizado

```typescript
// src/contexts/AuthContext.tsx
export function AuthProvider({ children }: { children: React.ReactNode }) {
  const [user, setUser] = useState<User | null>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    // Verificar si hay token guardado
    const token = localStorage.getItem('access_token');
    if (token) {
      // Obtener perfil del usuario
      fetchWithAuth('/users/me')
        .then(data => setUser(data))
        .catch(() => {
          localStorage.removeItem('access_token');
          localStorage.removeItem('refresh_token');
        })
        .finally(() => setLoading(false));
    } else {
      setLoading(false);
    }
  }, []);

  const signIn = async (email: string, password: string) => {
    const response = await fetch(`${API_BASE_URL}/auth/login`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ email, password })
    });

    if (!response.ok) {
      throw new Error('Credenciales inválidas');
    }

    const { access_token, refresh_token, user } = await response.json();

    localStorage.setItem('access_token', access_token);
    localStorage.setItem('refresh_token', refresh_token);
    setUser(user);
  };

  const signOut = async () => {
    localStorage.removeItem('access_token');
    localStorage.removeItem('refresh_token');
    setUser(null);
  };

  return (
    <AuthContext.Provider value={{ user, signIn, signOut, loading }}>
      {children}
    </AuthContext.Provider>
  );
}
```

---

## 📋 Checklist de Integración

### Fase 1: Setup
- [ ] Crear carpeta `src/services/`
- [ ] Implementar `api.ts` con `fetchWithAuth`
- [ ] Implementar `auth.service.ts`
- [ ] Implementar `appointments.service.ts`
- [ ] Implementar `services.service.ts`
- [ ] Implementar `workers.service.ts`
- [ ] Actualizar `.env` con `VITE_API_URL`

### Fase 2: Autenticación
- [ ] Actualizar `AuthContext` para usar backend Python
- [ ] Implementar refresh token logic
- [ ] Probar login con usuario real
- [ ] Probar logout
- [ ] Probar renovación de token

### Fase 3: WorkerHome
- [ ] Reemplazar Supabase por `appointmentsService`
- [ ] Probar carga de citas del día
- [ ] Probar acción "Iniciar cita"
- [ ] Probar acción "Finalizar cita"
- [ ] Probar acción "Cancelar cita"

### Fase 4: AdminDashboard
- [ ] Implementar `stats.service.ts`
- [ ] Conectar KPIs con backend
- [ ] Conectar mapa de calor con backend
- [ ] Probar todas las vistas (Hoy/Semana/Mes)

### Fase 5: Calendarios
- [ ] WorkerCalendar: Vista semanal
- [ ] WorkerCalendar: Vista mensual
- [ ] AdminCalendar: Vista día
- [ ] AdminCalendar: Vista semana
- [ ] AdminCalendar: Vista mes

### Fase 6: Gestores
- [ ] ServicesManager: CRUD completo
- [ ] TeamManager: CRUD completo
- [ ] ConversationsManager: Lectura
- [ ] ClientsManager: (futuro)

### Fase 7: Testing
- [ ] Login funciona
- [ ] Dashboard trabajador operativo
- [ ] Dashboard admin operativo
- [ ] Calendarios funcionan
- [ ] CRUD de servicios funciona
- [ ] CRUD de trabajadores funciona
- [ ] Permisos funcionan (workers solo ven sus citas)

---

## 🎨 Sistema de Diseño

### Colores Principales

```css
/* Primarios */
--blue-600: #2563EB;    /* Botones primarios */
--blue-500: #3B82F6;    /* Gradientes */

/* Semánticos */
--green-600: #10B981;   /* Éxito, confirmada */
--yellow-500: #F59E0B;  /* Pendiente, advertencia */
--red-600: #EF4444;     /* Error, cancelada */
--gray-600: #6B7280;    /* Neutral */

/* Fondos */
--gray-50: #F9FAFB;     /* Fondo general */
--white: #FFFFFF;       /* Tarjetas */
```

### Componentes Reutilizables

**Botón Primario:**
```tsx
<button className="w-full bg-blue-600 hover:bg-blue-700 text-white py-4 rounded-xl font-semibold flex items-center justify-center space-x-2 transition-colors">
  <Icon className="w-5 h-5" />
  <span>Acción</span>
</button>
```

**Tarjeta:**
```tsx
<div className="bg-white rounded-2xl shadow p-4">
  {/* Contenido */}
</div>
```

**Mega-Tarjeta (Cita Activa):**
```tsx
<div className="bg-gradient-to-br from-blue-500 to-blue-600 rounded-3xl shadow-2xl p-6 text-white min-h-[60vh] flex flex-col justify-between">
  {/* Cita activa */}
</div>
```

**Badge de Estado:**
```tsx
<span className={`inline-flex items-center px-3 py-1 rounded-full text-xs font-medium ${
  status === 'confirmed' ? 'bg-green-100 text-green-700' :
  status === 'pending' ? 'bg-yellow-100 text-yellow-700' :
  status === 'cancelled' ? 'bg-red-100 text-red-700' :
  'bg-blue-100 text-blue-700'
}`}>
  {statusText}
</span>
```

---

## 💡 Claves Fundamentales

### 1. Mobile-First Siempre

```tsx
// ✅ CORRECTO: Diseño móvil primero
<div className="flex flex-col md:flex-row">
  <div className="w-full md:w-1/2">...</div>
  <div className="w-full md:w-1/2">...</div>
</div>

// ❌ INCORRECTO: Diseño desktop primero
<div className="flex-row">
  <div className="w-1/2">...</div>
  <div className="w-1/2">...</div>
</div>
```

### 2. Touch Targets Grandes

```tsx
// ✅ CORRECTO: Botón táctil grande (>48px)
<button className="py-4 px-6">Click</button>

// ❌ INCORRECTO: Botón pequeño
<button className="py-1 px-2">Click</button>
```

### 3. Zona del Pulgar

```tsx
// ✅ CORRECTO: Acciones críticas abajo
<div className="fixed bottom-0 left-0 right-0 p-4">
  <button>Finalizar Cita</button>
</div>

// ❌ INCORRECTO: Acciones arriba
<div className="fixed top-0 left-0 right-0 p-4">
  <button>Finalizar Cita</button>
</div>
```

### 4. Colores Semánticos Consistentes

```tsx
// ✅ CORRECTO: Verde para confirmada
<div className="bg-green-100 text-green-700">Confirmada</div>

// ❌ INCORRECTO: Color arbitrario
<div className="bg-purple-100 text-purple-700">Confirmada</div>
```

---

## 🆘 Recursos y Soporte

### Documentación Técnica
- `02_API_ENDPOINTS.md` - Especificación completa de API
- `06_GUIA_INTEGRACION.md` - Guía paso a paso de integración
- `04_ARQUITECTURA.md` - Arquitectura del sistema

### Diseño UX/UI
- `02_Informe marco.docx` - Documento principal de diseño
- `01_Estudio de pantallas_El proyecto detallado.docx` - Flujos de usuario

### Stack Tecnológico
```json
{
  "framework": "React 18.3.1",
  "language": "TypeScript 5.5.3",
  "bundler": "Vite 5.4.2",
  "styling": "Tailwind CSS 3.4.1",
  "icons": "Lucide React 0.344.0",
  "state": "React Context API"
}
```

---

## 🎯 Próximos Pasos

### Inmediatos
1. Leer `06_GUIA_INTEGRACION.md`
2. Crear carpeta `src/services/`
3. Implementar `api.ts` y services
4. Actualizar `AuthContext`
5. Probar login con backend Python

### Corto Plazo
1. Integrar WorkerHome
2. Integrar AdminDashboard
3. Integrar calendarios
4. Testing completo

### Medio Plazo
1. Optimizaciones de performance
2. PWA (service worker, cache)
3. Modo offline
4. Notificaciones push

---

## 🚀 ¡Adelante!

**El frontend está listo. Solo necesita conectarse al backend Python.**

**Tu misión:**
1. Crear la capa de servicios (`src/services/`)
2. Reemplazar llamadas a Supabase por llamadas al backend Python
3. Probar que todo funciona igual que antes
4. Celebrar 🎉

**¡Vamos!** 💪

---

**Última actualización:** 26 de Noviembre de 2025
**Próxima revisión:** Cuando la integración esté completa
