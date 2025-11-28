# Guía de Integración Frontend-Backend
**Fecha:** 26 de Noviembre de 2025
**Versión:** 1.0

---

## 🎯 Propósito

Esta guía explica cómo conectar el frontend React actual con el backend Python futuro.

---

## 📦 Estado Actual

### Frontend (React):
- Usa datos mock hardcodeados
- Cliente Supabase para auth temporal
- No hay llamadas HTTP a backend custom

### Backend (Por implementar):
- API REST en Python
- Base de datos MySQL
- JWT para autenticación

---

## 🔄 Proceso de Migración

### Paso 1: Variables de Entorno

**Crear `.env` con variables del backend:**

```env
# Eliminar estas (Supabase temporal)
# VITE_SUPABASE_URL=...
# VITE_SUPABASE_ANON_KEY=...

# Añadir estas (Backend Python)
VITE_API_BASE_URL=https://api.tu-dominio.com/v1
VITE_API_TIMEOUT=30000
```

---

### Paso 2: Crear Cliente HTTP

**Crear `src/lib/api.ts`:**

```typescript
const API_BASE_URL = import.meta.env.VITE_API_BASE_URL;

interface ApiConfig {
  method: 'GET' | 'POST' | 'PATCH' | 'DELETE';
  endpoint: string;
  body?: any;
  token?: string;
}

async function apiCall<T>({ method, endpoint, body, token }: ApiConfig): Promise<T> {
  const headers: HeadersInit = {
    'Content-Type': 'application/json',
  };

  if (token) {
    headers['Authorization'] = `Bearer ${token}`;
  }

  const response = await fetch(`${API_BASE_URL}${endpoint}`, {
    method,
    headers,
    body: body ? JSON.stringify(body) : undefined,
  });

  if (!response.ok) {
    const error = await response.json();
    throw new Error(error.message || 'Error en la petición');
  }

  return response.json();
}

// Exportar funciones helper
export const api = {
  get: <T>(endpoint: string, token?: string) =>
    apiCall<T>({ method: 'GET', endpoint, token }),

  post: <T>(endpoint: string, body: any, token?: string) =>
    apiCall<T>({ method: 'POST', endpoint, body, token }),

  patch: <T>(endpoint: string, body: any, token?: string) =>
    apiCall<T>({ method: 'PATCH', endpoint, body, token }),

  delete: <T>(endpoint: string, token?: string) =>
    apiCall<T>({ method: 'DELETE', endpoint, token }),
};
```

---

### Paso 3: Actualizar AuthContext

**Modificar `src/contexts/AuthContext.tsx`:**

```typescript
import { api } from '../lib/api';

// Eliminar import de supabase
// import { supabase } from '../lib/supabase';

interface LoginResponse {
  token: string;
  refresh_token: string;
  expires_in: number;
  user: {
    id: string;
    email: string;
    role: string;
    full_name: string;
  };
}

const signIn = async (email: string, password: string) => {
  try {
    const data = await api.post<LoginResponse>('/auth/login', {
      email,
      password,
    });

    // Guardar token en localStorage
    localStorage.setItem('token', data.token);
    localStorage.setItem('refresh_token', data.refresh_token);

    setUser(data.user);
    setProfile(data.user);
  } catch (error) {
    console.error('Error de login:', error);
    throw error;
  }
};

const signOut = async () => {
  const token = localStorage.getItem('token');

  try {
    await api.post('/auth/logout', {}, token);
  } catch (error) {
    console.error('Error al cerrar sesión:', error);
  } finally {
    localStorage.removeItem('token');
    localStorage.removeItem('refresh_token');
    setUser(null);
    setProfile(null);
  }
};
```

---

### Paso 4: Crear Servicios de Datos

**Crear `src/services/appointments.ts`:**

```typescript
import { api } from '../lib/api';

export interface Appointment {
  id: string;
  time: string;
  client: string;
  service: string;
  worker: string;
  duration: number;
  status: 'confirmed' | 'pending' | 'completed' | 'cancelled';
}

export const appointmentsService = {
  // Trabajador - Citas del día
  async getWorkerToday(date?: string): Promise<any> {
    const token = localStorage.getItem('token');
    const endpoint = date
      ? `/appointments/worker/today?date=${date}`
      : '/appointments/worker/today';
    return api.get(endpoint, token);
  },

  // Trabajador - Citas de la semana
  async getWorkerWeek(startDate: string): Promise<any> {
    const token = localStorage.getItem('token');
    return api.get(`/appointments/worker/week?start_date=${startDate}`, token);
  },

  // Trabajador - Citas del mes
  async getWorkerMonth(year: number, month: number): Promise<any> {
    const token = localStorage.getItem('token');
    return api.get(`/appointments/worker/month?year=${year}&month=${month}`, token);
  },

  // Admin - Todas las citas
  async getAdminAll(view: 'day' | 'week' | 'month', date: string): Promise<any> {
    const token = localStorage.getItem('token');
    return api.get(`/appointments/admin/all?view=${view}&date=${date}`, token);
  },

  // Actualizar cita
  async update(id: string, data: Partial<Appointment>): Promise<Appointment> {
    const token = localStorage.getItem('token');
    return api.patch(`/appointments/${id}`, data, token);
  },

  // Eliminar cita
  async delete(id: string): Promise<void> {
    const token = localStorage.getItem('token');
    return api.delete(`/appointments/${id}`, token);
  },

  // Iniciar cita
  async start(id: string): Promise<any> {
    const token = localStorage.getItem('token');
    return api.patch(`/appointments/${id}/start`, {}, token);
  },

  // Completar cita
  async complete(id: string, notes?: string): Promise<any> {
    const token = localStorage.getItem('token');
    return api.patch(`/appointments/${id}/complete`, { notes }, token);
  },

  // Cancelar cita
  async cancel(id: string, reason: string): Promise<any> {
    const token = localStorage.getItem('token');
    return api.patch(`/appointments/${id}/cancel`, { reason }, token);
  },
};
```

**Crear `src/services/stats.ts`:**

```typescript
import { api } from '../lib/api';

export const statsService = {
  // Dashboard principal
  async getDashboard(startDate?: string, endDate?: string): Promise<any> {
    const token = localStorage.getItem('token');
    let endpoint = '/stats/dashboard';

    if (startDate && endDate) {
      endpoint += `?start_date=${startDate}&end_date=${endDate}`;
    }

    return api.get(endpoint, token);
  },

  // Mapa de calor / ocupación
  async getOccupancy(view: 'today' | 'week' | 'month', date: string): Promise<any> {
    const token = localStorage.getItem('token');
    return api.get(`/stats/occupancy?view=${view}&date=${date}`, token);
  },
};
```

---

### Paso 5: Actualizar Componentes

#### WorkerHome.tsx

**Reemplazar datos mock con llamadas API:**

```typescript
import { appointmentsService } from '../services/appointments';
import { useState, useEffect } from 'react';

export default function WorkerHome() {
  const [todayData, setTodayData] = useState<any>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    loadTodayAppointments();
  }, []);

  const loadTodayAppointments = async () => {
    try {
      setLoading(true);
      const data = await appointmentsService.getWorkerToday();
      setTodayData(data);
    } catch (err) {
      setError('Error al cargar las citas');
      console.error(err);
    } finally {
      setLoading(false);
    }
  };

  const handleStartAppointment = async (id: string) => {
    try {
      await appointmentsService.start(id);
      await loadTodayAppointments(); // Recargar datos
    } catch (err) {
      console.error('Error al iniciar cita:', err);
    }
  };

  const handleCompleteAppointment = async (id: string) => {
    try {
      await appointmentsService.complete(id);
      await loadTodayAppointments(); // Recargar datos
    } catch (err) {
      console.error('Error al completar cita:', err);
    }
  };

  if (loading) {
    return <div>Cargando...</div>;
  }

  if (error) {
    return <div>Error: {error}</div>;
  }

  // Usar todayData.current, todayData.upcoming, etc.
  const currentAppointment = todayData?.current;
  const upcomingAppointments = todayData?.upcoming || [];

  // Resto del componente igual...
}
```

#### AdminCalendar.tsx

**Reemplazar datos mock:**

```typescript
import { appointmentsService } from '../services/appointments';
import { useState, useEffect } from 'react';

export default function AdminCalendar() {
  const [appointments, setAppointments] = useState<any>({});
  const [view, setView] = useState<'today' | 'week' | 'month'>('today');
  const [currentDate, setCurrentDate] = useState(new Date());
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    loadAppointments();
  }, [view, currentDate]);

  const loadAppointments = async () => {
    try {
      setLoading(true);
      const dateStr = currentDate.toISOString().split('T')[0];
      const data = await appointmentsService.getAdminAll(view, dateStr);

      // Transformar data al formato que usa el componente
      if (view === 'month' && data.appointments_by_day) {
        setAppointments(data.appointments_by_day);
      } else if (view === 'week' && data.days) {
        // Transformar array de días a objeto indexado
        const byDay = {};
        data.days.forEach(day => {
          const dayNum = new Date(day.date).getDate();
          byDay[dayNum] = day.appointments;
        });
        setAppointments(byDay);
      } else if (view === 'today' && data.appointments) {
        const dayNum = currentDate.getDate();
        setAppointments({ [dayNum]: data.appointments });
      }
    } catch (err) {
      console.error('Error al cargar citas:', err);
    } finally {
      setLoading(false);
    }
  };

  // Resto del componente...
}
```

#### AdminDashboard.tsx

**Reemplazar KPIs con datos reales:**

```typescript
import { statsService } from '../services/stats';
import { useState, useEffect } from 'react';

export default function AdminDashboard() {
  const [stats, setStats] = useState<any>(null);
  const [occupancy, setOccupancy] = useState<any>(null);
  const [timeContext, setTimeContext] = useState<'today' | 'week' | 'month'>('week');

  useEffect(() => {
    loadDashboardData();
  }, [timeContext]);

  const loadDashboardData = async () => {
    try {
      // Cargar estadísticas generales
      const statsData = await statsService.getDashboard();
      setStats(statsData);

      // Cargar mapa de calor
      const today = new Date().toISOString().split('T')[0];
      const occupancyData = await statsService.getOccupancy(timeContext, today);
      setOccupancy(occupancyData);
    } catch (err) {
      console.error('Error al cargar dashboard:', err);
    }
  };

  // Usar stats y occupancy en lugar de datos mock
  const kpis = [
    {
      icon: <DollarSign className="w-5 h-5" />,
      value: `${stats?.revenue?.total || '0'}€`,
      label: 'Ingresos Reales',
      subtitle: 'Obj: 1,500€',
      progress: stats ? (parseFloat(stats.revenue.total) / 1500) * 100 : 0,
      color: 'bg-green-500'
    },
    // ... más KPIs usando stats
  ];

  // Para el mapa de calor, usar occupancy.slots, occupancy.days, etc.
}
```

#### AppointmentEditor.tsx

**Conectar guardado/eliminación:**

```typescript
import { appointmentsService } from '../services/appointments';

export default function AppointmentEditor({ appointment, onSave, onDelete, onClose }) {
  const [saving, setSaving] = useState(false);

  const handleSave = async () => {
    try {
      setSaving(true);
      await appointmentsService.update(appointment.id, formData);
      onSave(formData); // Callback para actualizar UI
      onClose();
    } catch (err) {
      console.error('Error al guardar:', err);
      alert('Error al guardar la cita');
    } finally {
      setSaving(false);
    }
  };

  const handleDelete = async () => {
    try {
      setSaving(true);
      await appointmentsService.delete(appointment.id);
      onDelete(appointment.id); // Callback para actualizar UI
      onClose();
    } catch (err) {
      console.error('Error al eliminar:', err);
      alert('Error al eliminar la cita');
    } finally {
      setSaving(false);
    }
  };

  // Resto del componente igual, pero con saving state
}
```

---

## 🔧 Manejo de Errores

### Interceptor de Errores

**Añadir a `src/lib/api.ts`:**

```typescript
export class ApiError extends Error {
  constructor(public status: number, message: string) {
    super(message);
    this.name = 'ApiError';
  }
}

async function apiCall<T>({ method, endpoint, body, token }: ApiConfig): Promise<T> {
  // ... headers setup ...

  try {
    const response = await fetch(`${API_BASE_URL}${endpoint}`, {
      method,
      headers,
      body: body ? JSON.stringify(body) : undefined,
    });

    if (response.status === 401) {
      // Token expirado - intentar refresh
      const refreshed = await refreshToken();
      if (refreshed) {
        // Reintentar con nuevo token
        return apiCall({ method, endpoint, body, token: refreshed });
      } else {
        // Redirigir a login
        localStorage.clear();
        window.location.href = '/';
        throw new ApiError(401, 'Sesión expirada');
      }
    }

    if (!response.ok) {
      const error = await response.json();
      throw new ApiError(response.status, error.message || 'Error en la petición');
    }

    return response.json();
  } catch (error) {
    if (error instanceof ApiError) {
      throw error;
    }
    throw new Error('Error de conexión con el servidor');
  }
}

async function refreshToken(): Promise<string | null> {
  const refreshToken = localStorage.getItem('refresh_token');
  if (!refreshToken) return null;

  try {
    const response = await fetch(`${API_BASE_URL}/auth/refresh`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ refresh_token: refreshToken }),
    });

    if (!response.ok) return null;

    const data = await response.json();
    localStorage.setItem('token', data.token);
    return data.token;
  } catch {
    return null;
  }
}
```

---

## 🧪 Testing de Integración

### 1. Probar Autenticación

```typescript
// En consola del navegador
const testLogin = async () => {
  const response = await fetch('http://localhost:8000/v1/auth/login', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({
      email: 'admin@amo.com',
      password: 'password123'
    })
  });
  const data = await response.json();
  console.log('Login response:', data);
  localStorage.setItem('token', data.token);
};

testLogin();
```

### 2. Probar Endpoints de Citas

```typescript
const testAppointments = async () => {
  const token = localStorage.getItem('token');
  const response = await fetch('http://localhost:8000/v1/appointments/worker/today', {
    headers: {
      'Authorization': `Bearer ${token}`
    }
  });
  const data = await response.json();
  console.log('Appointments:', data);
};

testAppointments();
```

---

## 📋 Checklist de Integración

### Frontend:
- [ ] Crear `src/lib/api.ts` con cliente HTTP
- [ ] Crear `src/services/appointments.ts`
- [ ] Crear `src/services/stats.ts`
- [ ] Actualizar `AuthContext.tsx` para usar backend
- [ ] Actualizar `WorkerHome.tsx` con llamadas API
- [ ] Actualizar `WorkerCalendar.tsx` con llamadas API
- [ ] Actualizar `AdminDashboard.tsx` con llamadas API
- [ ] Actualizar `AdminCalendar.tsx` con llamadas API
- [ ] Actualizar `AppointmentEditor.tsx` con guardado real
- [ ] Añadir estados de loading en todos los componentes
- [ ] Añadir manejo de errores en todos los componentes
- [ ] Configurar variables de entorno `.env`
- [ ] Eliminar dependencia de Supabase
- [ ] Testing de integración

### Backend:
- [ ] API corriendo en puerto específico
- [ ] CORS configurado para origen del frontend
- [ ] Todos los endpoints implementados según documentación
- [ ] JWT funcionando correctamente
- [ ] Base de datos MySQL con datos de prueba
- [ ] Respuestas JSON con estructura exacta documentada

---

## 🚀 Despliegue

### Desarrollo Local:

1. Backend en `http://localhost:8000`
2. Frontend en `http://localhost:5173`
3. `.env` apuntando a `http://localhost:8000/v1`

### Producción:

1. Backend en `https://api.tu-dominio.com`
2. Frontend en `https://app.tu-dominio.com`
3. `.env.production` con URL de producción:
   ```env
   VITE_API_BASE_URL=https://api.tu-dominio.com/v1
   ```

4. Build del frontend:
   ```bash
   npm run build
   ```

5. Subir carpeta `dist/` al servidor

---

## 📞 Soporte

Si algo no funciona:
1. Revisar consola del navegador (errores JavaScript)
2. Revisar Network tab (errores HTTP)
3. Verificar que backend devuelve JSON correcto
4. Verificar que CORS está configurado
5. Verificar que tokens JWT son válidos

---

**Última actualización:** 26 de Noviembre de 2025
