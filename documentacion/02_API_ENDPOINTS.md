# Especificación de API REST - Plataforma AMO
**Última actualización:** 26 de Noviembre de 2025
**Versión:** 1.1.0

---

## 📋 Introducción

Este documento define todos los endpoints que el backend Python debe implementar para soportar el frontend React de la plataforma AMO.

**Base URL:** `https://api.tu-dominio.com/v1`

**Autenticación:** JWT Bearer Token en header `Authorization: Bearer <token>`

---

## 🔐 Autenticación

### POST /auth/login
Autentica un usuario y devuelve un token JWT.

**Request:**
```json
{
  "email": "worker@amo.com",
  "password": "password123"
}
```

**Response 200:**
```json
{
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "refresh_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "expires_in": 3600,
  "user": {
    "id": "uuid-v4",
    "email": "worker@amo.com",
    "role": "worker",
    "full_name": "Juan Trabajador",
    "created_at": "2025-11-25T10:00:00Z"
  }
}
```

**Response 401:**
```json
{
  "error": "invalid_credentials",
  "message": "Email o contraseña incorrectos"
}
```

---

### POST /auth/refresh
Renueva un token JWT expirado.

**Request:**
```json
{
  "refresh_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
}
```

**Response 200:**
```json
{
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "expires_in": 3600
}
```

---

### POST /auth/logout
Invalida el token actual (blacklist).

**Headers:** `Authorization: Bearer <token>`

**Response 200:**
```json
{
  "message": "Sesión cerrada exitosamente"
}
```

---

## 👤 Perfil de Usuario

### GET /users/me
Obtiene el perfil del usuario autenticado.

**Headers:** `Authorization: Bearer <token>`

**Response 200:**
```json
{
  "id": "uuid-v4",
  "email": "worker@amo.com",
  "role": "worker",
  "full_name": "Juan Trabajador",
  "phone": "+34 600 123 456",
  "avatar_url": "https://cdn.amo.com/avatars/user123.jpg",
  "created_at": "2025-11-25T10:00:00Z",
  "updated_at": "2025-11-25T10:00:00Z"
}
```

---

### PATCH /users/me
Actualiza el perfil del usuario autenticado.

**Headers:** `Authorization: Bearer <token>`

**Request:**
```json
{
  "full_name": "Juan Carlos Trabajador",
  "phone": "+34 600 999 888"
}
```

**Response 200:**
```json
{
  "id": "uuid-v4",
  "email": "worker@amo.com",
  "role": "worker",
  "full_name": "Juan Carlos Trabajador",
  "phone": "+34 600 999 888",
  "updated_at": "2025-11-25T15:30:00Z"
}
```

---

## 📅 Citas (Appointments)

### GET /appointments/worker/today
Obtiene las citas del trabajador autenticado para el día actual.

**Headers:** `Authorization: Bearer <token>`

**Query Params:**
- `date` (opcional): Fecha en formato ISO 8601 (default: hoy)

**Response 200:**
```json
{
  "date": "2025-11-25",
  "total": 5,
  "current": {
    "id": "apt-001",
    "client": {
      "id": "client-123",
      "name": "María García",
      "phone": "+34 600 111 222",
      "email": "maria@example.com"
    },
    "service": {
      "id": "service-456",
      "name": "Corte y Peinado",
      "duration_minutes": 45,
      "price": "35.00"
    },
    "start_time": "14:30:00",
    "end_time": "15:15:00",
    "status": "in_progress",
    "notes": "Cliente prefiere corte moderno",
    "created_at": "2025-11-20T09:00:00Z"
  },
  "upcoming": [
    {
      "id": "apt-002",
      "client": {
        "id": "client-456",
        "name": "Juan Pérez",
        "phone": "+34 600 333 444"
      },
      "service": {
        "id": "service-123",
        "name": "Corte",
        "duration_minutes": 30,
        "price": "25.00"
      },
      "start_time": "15:30:00",
      "end_time": "16:00:00",
      "status": "pending",
      "notes": null
    }
  ],
  "completed": [
    {
      "id": "apt-000",
      "client": {
        "name": "Pedro Sánchez"
      },
      "service": {
        "name": "Barba",
        "price": "15.00"
      },
      "start_time": "13:00:00",
      "end_time": "13:30:00",
      "status": "completed",
      "completed_at": "2025-11-25T13:28:00Z"
    }
  ]
}
```

---

### GET /appointments/worker/week
Obtiene las citas del trabajador autenticado para una semana específica.

**Headers:** `Authorization: Bearer <token>`

**Query Params:**
- `start_date` (requerido): Fecha de inicio de la semana en formato ISO 8601 (ej: "2025-11-25")

**Response 200:**
```json
{
  "start_date": "2025-11-25",
  "end_date": "2025-12-01",
  "days": [
    {
      "date": "2025-11-25",
      "day_name": "lunes",
      "appointments": [
        {
          "id": "apt-001",
          "client": {
            "name": "María García"
          },
          "service": {
            "name": "Corte y Peinado",
            "duration_minutes": 45,
            "price": "35.00"
          },
          "start_time": "09:00:00",
          "end_time": "09:45:00",
          "status": "confirmed"
        }
      ]
    },
    {
      "date": "2025-11-26",
      "day_name": "martes",
      "appointments": []
    }
  ]
}
```

---

### GET /appointments/worker/month
Obtiene las citas del trabajador autenticado para un mes específico.

**Headers:** `Authorization: Bearer <token>`

**Query Params:**
- `year` (requerido): Año (ej: 2025)
- `month` (requerido): Mes (1-12)

**Response 200:**
```json
{
  "year": 2025,
  "month": 11,
  "month_name": "noviembre",
  "appointments": [
    {
      "id": "apt-001",
      "date": "2025-11-25",
      "client": {
        "name": "María García"
      },
      "service": {
        "name": "Corte y Peinado",
        "price": "35.00"
      },
      "start_time": "09:00:00",
      "status": "confirmed"
    },
    {
      "id": "apt-002",
      "date": "2025-11-25",
      "client": {
        "name": "Juan Pérez"
      },
      "service": {
        "name": "Corte Simple",
        "price": "25.00"
      },
      "start_time": "10:00:00",
      "status": "pending"
    }
  ],
  "summary": {
    "total_appointments": 25,
    "by_status": {
      "pending": 5,
      "confirmed": 8,
      "completed": 10,
      "cancelled": 2
    }
  }
}
```

---

### GET /appointments/:id
Obtiene los detalles de una cita específica.

**Headers:** `Authorization: Bearer <token>`

**Response 200:**
```json
{
  "id": "apt-001",
  "worker": {
    "id": "worker-789",
    "name": "Juan Trabajador"
  },
  "client": {
    "id": "client-123",
    "name": "María García",
    "phone": "+34 600 111 222",
    "email": "maria@example.com"
  },
  "service": {
    "id": "service-456",
    "name": "Corte y Peinado",
    "duration_minutes": 45,
    "price": "35.00"
  },
  "date": "2025-11-25",
  "start_time": "14:30:00",
  "end_time": "15:15:00",
  "status": "in_progress",
  "notes": "Cliente prefiere corte moderno",
  "created_at": "2025-11-20T09:00:00Z",
  "updated_at": "2025-11-25T14:30:00Z"
}
```

---

### PATCH /appointments/:id/start
Inicia una cita (cambia estado a "in_progress").

**Headers:** `Authorization: Bearer <token>`

**Response 200:**
```json
{
  "id": "apt-001",
  "status": "in_progress",
  "started_at": "2025-11-25T14:30:15Z"
}
```

**Response 400:**
```json
{
  "error": "invalid_status",
  "message": "La cita no está en estado 'pending'"
}
```

---

### PATCH /appointments/:id/complete
Finaliza una cita (cambia estado a "completed").

**Headers:** `Authorization: Bearer <token>`

**Request (opcional):**
```json
{
  "notes": "Cliente satisfecho. Próxima cita en 1 mes",
  "actual_price": "35.00"
}
```

**Response 200:**
```json
{
  "id": "apt-001",
  "status": "completed",
  "completed_at": "2025-11-25T15:10:00Z",
  "notes": "Cliente satisfecho. Próxima cita en 1 mes"
}
```

---

### PATCH /appointments/:id/cancel
Cancela una cita.

**Headers:** `Authorization: Bearer <token>`

**Request:**
```json
{
  "reason": "Cliente no disponible",
  "cancelled_by": "worker"
}
```

**Response 200:**
```json
{
  "id": "apt-001",
  "status": "cancelled",
  "cancelled_at": "2025-11-25T14:25:00Z",
  "cancel_reason": "Cliente no disponible"
}
```

---

### PATCH /appointments/:id
Actualiza los datos de una cita existente.

**Headers:** `Authorization: Bearer <token>`

**Request:**
```json
{
  "client": "María García López",
  "service_id": "service-456",
  "worker_id": "worker-789",
  "date": "2025-11-26",
  "start_time": "10:30:00",
  "duration_minutes": 60,
  "status": "confirmed",
  "notes": "Cliente prefiere corte moderno"
}
```

**Response 200:**
```json
{
  "id": "apt-001",
  "client": "María García López",
  "service": {
    "id": "service-456",
    "name": "Corte y Peinado",
    "duration_minutes": 60,
    "price": "35.00"
  },
  "worker": {
    "id": "worker-789",
    "name": "Laura Martínez"
  },
  "date": "2025-11-26",
  "start_time": "10:30:00",
  "end_time": "11:30:00",
  "status": "confirmed",
  "notes": "Cliente prefiere corte moderno",
  "updated_at": "2025-11-26T09:15:00Z"
}
```

**Response 404:**
```json
{
  "error": "not_found",
  "message": "Cita no encontrada"
}
```

---

### DELETE /appointments/:id
Elimina/cancela permanentemente una cita.

**Headers:** `Authorization: Bearer <token>`

**Response 204:**
```
No Content
```

**Response 404:**
```json
{
  "error": "not_found",
  "message": "Cita no encontrada"
}
```

---

### POST /appointments
Crea una nueva cita (solo admin).

**Headers:** `Authorization: Bearer <token>`

**Request:**
```json
{
  "worker_id": "worker-789",
  "client_id": "client-123",
  "service_id": "service-456",
  "date": "2025-11-26",
  "start_time": "10:00:00",
  "notes": "Primera vez del cliente"
}
```

**Response 201:**
```json
{
  "id": "apt-003",
  "worker_id": "worker-789",
  "client_id": "client-123",
  "service_id": "service-456",
  "date": "2025-11-26",
  "start_time": "10:00:00",
  "end_time": "10:45:00",
  "status": "pending",
  "created_at": "2025-11-25T16:00:00Z"
}
```

---

## 👥 Clientes

### GET /clients
Lista todos los clientes (con paginación).

**Headers:** `Authorization: Bearer <token>`

**Query Params:**
- `page` (default: 1)
- `limit` (default: 20, max: 100)
- `search` (opcional): Buscar por nombre, email o teléfono

**Response 200:**
```json
{
  "data": [
    {
      "id": "client-123",
      "name": "María García",
      "email": "maria@example.com",
      "phone": "+34 600 111 222",
      "total_appointments": 15,
      "last_appointment": "2025-11-20",
      "created_at": "2024-06-15T10:00:00Z"
    }
  ],
  "pagination": {
    "page": 1,
    "limit": 20,
    "total": 150,
    "total_pages": 8
  }
}
```

---

### GET /clients/:id
Obtiene los detalles de un cliente específico.

**Headers:** `Authorization: Bearer <token>`

**Response 200:**
```json
{
  "id": "client-123",
  "name": "María García",
  "email": "maria@example.com",
  "phone": "+34 600 111 222",
  "notes": "Alérgica a ciertos productos",
  "total_appointments": 15,
  "total_spent": "525.00",
  "created_at": "2024-06-15T10:00:00Z",
  "recent_appointments": [
    {
      "id": "apt-001",
      "service": "Corte y Peinado",
      "date": "2025-11-25",
      "status": "completed"
    }
  ]
}
```

---

### POST /clients
Crea un nuevo cliente.

**Headers:** `Authorization: Bearer <token>`

**Request:**
```json
{
  "name": "Ana López",
  "email": "ana@example.com",
  "phone": "+34 600 555 666",
  "notes": "Cliente recomendado por María"
}
```

**Response 201:**
```json
{
  "id": "client-789",
  "name": "Ana López",
  "email": "ana@example.com",
  "phone": "+34 600 555 666",
  "created_at": "2025-11-25T16:30:00Z"
}
```

---

## 💼 Servicios

### GET /services
Lista todos los servicios disponibles.

**Headers:** `Authorization: Bearer <token>`

**Response 200:**
```json
{
  "data": [
    {
      "id": "service-456",
      "name": "Corte y Peinado",
      "description": "Corte de pelo profesional con peinado incluido",
      "duration_minutes": 45,
      "price": "35.00",
      "category": "Corte",
      "active": true,
      "created_at": "2024-01-10T10:00:00Z"
    },
    {
      "id": "service-123",
      "name": "Corte Simple",
      "description": "Corte de pelo básico",
      "duration_minutes": 30,
      "price": "25.00",
      "category": "Corte",
      "active": true
    }
  ]
}
```

---

### GET /services/:id
Obtiene los detalles de un servicio específico.

**Headers:** `Authorization: Bearer <token>`

**Response 200:**
```json
{
  "id": "service-456",
  "name": "Corte y Peinado",
  "description": "Corte de pelo profesional con peinado incluido",
  "duration_minutes": 45,
  "price": "35.00",
  "category": "Corte",
  "active": true,
  "total_bookings": 350,
  "created_at": "2024-01-10T10:00:00Z"
}
```

---

### POST /services
Crea un nuevo servicio (solo admin).

**Headers:** `Authorization: Bearer <token>`

**Request:**
```json
{
  "name": "Tinte Completo",
  "description": "Tinte de todo el cabello",
  "duration_minutes": 90,
  "price": "65.00",
  "category": "Coloración"
}
```

**Response 201:**
```json
{
  "id": "service-999",
  "name": "Tinte Completo",
  "duration_minutes": 90,
  "price": "65.00",
  "active": true,
  "created_at": "2025-11-25T17:00:00Z"
}
```

---

## 📊 Estadísticas (Admin)

### GET /stats/occupancy
Obtiene datos de ocupación para el mapa de calor.

**Headers:** `Authorization: Bearer <token>`

**Query Params:**
- `view` (requerido): "today" | "week" | "month"
- `date` (opcional): Fecha de referencia en formato ISO 8601 (default: hoy)

**Response 200 (view=today):**
```json
{
  "view": "today",
  "date": "2025-11-26",
  "slots": [
    {
      "hour": "09:00",
      "saturation": 40,
      "simultaneous_appointments": 2,
      "appointments": [
        {
          "id": "apt-001",
          "time": "09:00",
          "client": "María García",
          "service": "Corte y Peinado",
          "worker": "Laura",
          "duration": 60,
          "status": "confirmed"
        }
      ]
    },
    {
      "hour": "10:00",
      "saturation": 80,
      "simultaneous_appointments": 4,
      "appointments": []
    }
  ]
}
```

**Response 200 (view=week):**
```json
{
  "view": "week",
  "start_date": "2025-11-25",
  "end_date": "2025-12-01",
  "days": [
    {
      "date": "2025-11-25",
      "day_name": "Lunes",
      "blocks": [
        {
          "label": "Mañana",
          "saturation": 65,
          "appointment_count": 8,
          "appointments": [
            {
              "id": "apt-001",
              "time": "09:00",
              "client": "María García",
              "service": "Corte y Peinado",
              "worker": "Laura",
              "duration": 60,
              "status": "confirmed"
            }
          ]
        },
        {
          "label": "Tarde",
          "saturation": 98,
          "appointment_count": 12,
          "appointments": []
        },
        {
          "label": "Noche",
          "saturation": 25,
          "appointment_count": 3,
          "appointments": []
        }
      ]
    }
  ]
}
```

**Response 200 (view=month):**
```json
{
  "view": "month",
  "year": 2025,
  "month": 11,
  "month_name": "noviembre",
  "days_of_week": [
    {
      "day_name": "Lunes",
      "blocks": [
        {
          "label": "Mañana",
          "saturation": 75,
          "appointment_count": 45
        },
        {
          "label": "Tarde",
          "saturation": 88,
          "appointment_count": 52
        },
        {
          "label": "Noche",
          "saturation": 25,
          "appointment_count": 12
        }
      ]
    }
  ]
}
```

**Notas:**
- `saturation`: Porcentaje de ocupación (0-100)
- `appointment_count`: Número total de citas en ese bloque/hora
- `simultaneous_appointments`: Citas que ocurren al mismo tiempo
- Frontend usará colores según saturación: gris (0), azul (<30), amarillo (30-70), naranja (70-95), rojo (>95)

---

### GET /appointments/admin/all
Obtiene todas las citas para el administrador (calendario completo).

**Headers:** `Authorization: Bearer <token>`

**Query Params:**
- `view` (requerido): "day" | "week" | "month"
- `date` (opcional): Fecha de referencia en formato ISO 8601 (default: hoy)
- `start_date` (opcional, para week): Fecha de inicio de semana
- `year` (opcional, para month): Año
- `month` (opcional, para month): Mes (1-12)

**Response 200 (view=day):**
```json
{
  "view": "day",
  "date": "2025-11-26",
  "appointments": [
    {
      "id": "apt-001",
      "time": "09:00",
      "client": "María García",
      "service": "Corte y Peinado",
      "worker": "Laura",
      "duration": 60,
      "status": "confirmed"
    }
  ]
}
```

**Response 200 (view=week):**
```json
{
  "view": "week",
  "start_date": "2025-11-25",
  "end_date": "2025-12-01",
  "days": [
    {
      "date": "2025-11-25",
      "day_name": "Lunes",
      "day_number": 25,
      "month_name": "nov",
      "is_today": false,
      "appointments": [
        {
          "id": "apt-001",
          "time": "09:00",
          "client": "María García",
          "service": "Corte y Peinado",
          "worker": "Laura",
          "duration": 60,
          "status": "confirmed"
        }
      ]
    }
  ]
}
```

**Response 200 (view=month):**
```json
{
  "view": "month",
  "year": 2025,
  "month": 11,
  "month_name": "noviembre",
  "appointments_by_day": {
    "1": [
      {
        "id": "apt-001",
        "time": "10:00",
        "client": "Alberto Vega",
        "service": "Corte Clásico",
        "worker": "Carlos",
        "duration": 45,
        "status": "confirmed"
      }
    ],
    "2": [],
    "3": []
  }
}
```

---

### GET /stats/dashboard
Obtiene estadísticas generales del negocio.

**Headers:** `Authorization: Bearer <token>`

**Query Params:**
- `start_date` (opcional): Fecha inicio en formato ISO 8601
- `end_date` (opcional): Fecha fin en formato ISO 8601

**Response 200:**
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
  "clients": {
    "total": 150,
    "new": 12,
    "returning": 138
  },
  "workers": {
    "total": 5,
    "active": 4
  },
  "top_services": [
    {
      "service_id": "service-456",
      "service_name": "Corte y Peinado",
      "count": 85,
      "revenue": "2975.00"
    }
  ]
}
```

---

## 🚨 Códigos de Estado HTTP

| Código | Significado |
|--------|-------------|
| 200 | OK - Solicitud exitosa |
| 201 | Created - Recurso creado exitosamente |
| 400 | Bad Request - Datos inválidos |
| 401 | Unauthorized - Token inválido o ausente |
| 403 | Forbidden - Permisos insuficientes |
| 404 | Not Found - Recurso no encontrado |
| 409 | Conflict - Conflicto con el estado actual |
| 422 | Unprocessable Entity - Validación fallida |
| 500 | Internal Server Error - Error del servidor |

---

## 🔒 Permisos por Rol

| Endpoint | Admin | Worker | Client |
|----------|-------|--------|--------|
| POST /auth/login | ✅ | ✅ | ✅ |
| GET /users/me | ✅ | ✅ | ✅ |
| GET /appointments/worker/today | ✅ | ✅ | ❌ |
| GET /appointments/worker/week | ✅ | ✅ | ❌ |
| GET /appointments/worker/month | ✅ | ✅ | ❌ |
| PATCH /appointments/:id/start | ✅ | ✅ | ❌ |
| PATCH /appointments/:id/complete | ✅ | ✅ | ❌ |
| PATCH /appointments/:id | ✅ | ✅ | ❌ |
| DELETE /appointments/:id | ✅ | ✅ | ❌ |
| POST /appointments | ✅ | ❌ | ❌ |
| GET /stats/occupancy | ✅ | ❌ | ❌ |
| GET /appointments/admin/all | ✅ | ❌ | ❌ |
| GET /clients | ✅ | ✅ | ❌ |
| POST /clients | ✅ | ✅ | ❌ |
| POST /services | ✅ | ❌ | ❌ |
| GET /stats/dashboard | ✅ | ❌ | ❌ |

---

## 📝 Notas de Implementación

### JWT Token
- **Algoritmo:** HS256 o RS256
- **Expiración:** 1 hora (3600 segundos)
- **Refresh token:** 30 días
- **Payload mínimo:**
  ```json
  {
    "sub": "user-id-uuid",
    "email": "user@amo.com",
    "role": "worker",
    "iat": 1732550400,
    "exp": 1732554000
  }
  ```

### Paginación
- Usar query params `page` y `limit`
- Incluir siempre objeto `pagination` en respuesta
- Límite máximo: 100 items por página

### Fechas y Horas
- **Formato:** ISO 8601 (UTC)
- **Ejemplo:** `2025-11-25T14:30:00Z`
- El frontend mostrará en timezone local del usuario

### Validaciones Comunes
- Email: Formato válido RFC 5322
- Teléfono: Formato internacional con +
- Contraseña: Mínimo 8 caracteres
- Nombres: Mínimo 2 caracteres, máximo 100

### Rate Limiting
- **Recomendado:** 100 requests por minuto por IP
- **Auth endpoints:** 5 intentos por 15 minutos

---

## 🔄 Versionado de API

- **Versión actual:** v1
- **URL base:** `/v1`
- Cambios breaking requieren nueva versión (v2, v3...)
- Mantener versión anterior 6 meses mínimo

---

**Documento vivo:** Este archivo se actualizará con nuevos endpoints según se implementen funcionalidades.
