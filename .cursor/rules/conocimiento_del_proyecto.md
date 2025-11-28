---
title: Plataforma AMO - Sistema de Gestión de Citas
description: Contexto general del proyecto, arquitectura y principios fundamentales
tags: [proyecto, arquitectura, mobile-first, gestion-citas, react, typescript, supabase, python]
---

# 🎯 Plataforma AMO - Contexto General del Proyecto

**Versión:** 0.8.0 (Frontend Completo + Base de Datos Funcional)
**Fecha:** 27 de Noviembre de 2025
**Estado:** Frontend 100% operativo → Migración a Backend Python en progreso

---

## 📖 ¿Qué es la Plataforma AMO?

**AMO** es un **sistema SaaS vertical de gestión de citas** diseñado específicamente para **negocios de servicios personales** como:

- 💇 Peluquerías y salones de belleza
- 💆 Clínicas de estética y spas
- 🏥 Consultorios médicos
- 💅 Centros de manicura y pedicura
- 🧘 Estudios de yoga y bienestar

---

## 🎯 Problema que Resuelve

### Para el Negocio (Propietarios/Administradores)
```
❌ ANTES                          ✅ CON AMO
─────────────────────────────────────────────────────────
📝 Agendas en papel              📱 Dashboard digital en tiempo real
📞 Llamadas constantes           🔔 Reservas online 24/7
🤷 Sin métricas ni KPIs           📊 Estadísticas y análisis completos
😵 Overbooking o huecos vacíos   🎯 Optimización de ocupación
💸 Pérdida de clientes           🔄 Base de datos centralizada
```

### Para los Trabajadores
```
❌ ANTES                          ✅ CON AMO
─────────────────────────────────────────────────────────
❓ No saben qué citas tienen     📅 Calendario personal actualizado
📱 WhatsApp caótico              🎯 Vista de "hoy" enfocada
⏰ Coordinación manual           ⚡ Notificaciones automáticas
📄 Info dispersa                 📋 Toda la info en una mega-tarjeta
```

### Para los Clientes (Futuro)
```
❌ ANTES                          ✅ CON AMO
─────────────────────────────────────────────────────────
📞 Llamar para reservar          📱 Reserva online instantánea
❓ No saben disponibilidad       👀 Ver horarios disponibles
⏰ No reciben recordatorios      🔔 Recordatorios automáticos
```

---

## 🌟 Filosofía del Proyecto

### "Información Compleja, Interacción Simple"

```
┌────────────────────────────────────────┐
│  Mucha Información Visible             │
│  (Todo lo que necesitas ver)           │
│                                         │
│  ↓                                      │
│                                         │
│  Pocas Acciones Necesarias             │
│  (Solo lo esencial, bien ubicado)      │
└────────────────────────────────────────┘
```

### Principios Fundamentales

#### 1. **Mobile-First ABSOLUTO**
```
Prioridad de diseño:
1. iPhone (375px)     ← MÁXIMA PRIORIDAD
2. iPad (768px)       ← SECUNDARIA
3. Desktop (1024px+)  ← TERCIARIA
```

**Reglas obligatorias:**
- Touch targets mínimo 48x48px
- Acciones críticas en "zona del pulgar" (parte inferior)
- Sin hover states (solo estados activos)
- Gestos táctiles naturales (swipe, tap, long-press)

#### 2. **Sistema de Colores Semántico Estricto**
```css
🟢 Verde (#10B981)    → Confirmada, En curso, Éxito
🟡 Amarillo (#F59E0B) → Pendiente, Advertencia
🔴 Rojo (#EF4444)     → Cancelada, Error
🔵 Azul (#2563EB)     → Completada, Primario
⚪ Gris (#6B7280)     → Neutral, Deshabilitado
```

**NO uses otros colores a menos que se solicite explícitamente.**

#### 3. **Mega-Tarjetas para Información Crítica**

La información MÁS IMPORTANTE ocupa el 60% de la pantalla:
```
┌─────────────────────────────┐
│                             │
│   🎯 CITA ACTIVA            │ 60%
│   Información completa      │ de
│   Gradiente visual          │ pantalla
│   Iconografía clara         │
│                             │
├─────────────────────────────┤
│ Próximas citas (lista)      │ 40%
└─────────────────────────────┘
```

#### 4. **Arquitectura de 3 Capas Bien Definida**
```
┌──────────────────────────────────┐
│  FRONTEND (React + TypeScript)   │ ← UI, UX, Validación básica
├──────────────────────────────────┤
│  BACKEND (Python + FastAPI)      │ ← Lógica de negocio, Seguridad
├──────────────────────────────────┤
│  DATABASE (MySQL)                 │ ← Datos, Integridad
└──────────────────────────────────┘
```

---

## 🏗️ Arquitectura del Sistema

### Stack Tecnológico

#### Frontend (Implementado)
```typescript
{
  "framework": "React 18.3.1",
  "language": "TypeScript 5.5.3",
  "bundler": "Vite 5.4.2",
  "styling": "Tailwind CSS 3.4.1",
  "icons": "Lucide React 0.344.0",
  "state": "React Context API",
  "http": "Fetch API nativo"
}
```

#### Backend (En migración)
```python
# Estado actual (TEMPORAL)
{
  "backend": "Supabase Edge Functions (Deno)",
  "database": "PostgreSQL (Supabase)",
  "auth": "Supabase Auth (JWT)"
}

# Estado objetivo (MIGRACIÓN EN PROGRESO)
{
  "backend": "Python + FastAPI 0.104+",
  "database": "MySQL 8+",
  "auth": "JWT custom (PyJWT)",
  "orm": "SQLAlchemy 2.0+",
  "validation": "Pydantic 2.0+",
  "hosting": "VPS Hostinger"
}
```

### Diagrama de Arquitectura

```
┌─────────────────────────────────────────────────┐
│         USUARIOS (Mobile + Tablet + Desktop)     │
│                                                  │
│  👨‍💼 Admin    👷 Trabajador    👤 Cliente (futuro) │
└────────────────────┬────────────────────────────┘
                     │
                     │ HTTPS/JSON (JWT Bearer Token)
                     ▼
┌─────────────────────────────────────────────────┐
│              FRONTEND (React SPA)                │
│  ─────────────────────────────────────────────  │
│  • 11 Componentes implementados                  │
│  • AuthContext (estado global)                   │
│  • Supabase Client (temporal)                    │
│  • Service Layer (futuro - Python API)           │
└────────────────────┬────────────────────────────┘
                     │
                     │ API REST
                     ▼
┌─────────────────────────────────────────────────┐
│           BACKEND API (Python FastAPI)           │
│  ─────────────────────────────────────────────  │
│  ACTUAL: Supabase Edge Functions (Temporal)      │
│  • create-worker (Edge Function)                 │
│  • RLS Policies (PostgreSQL)                     │
│                                                  │
│  FUTURO: Python FastAPI (En desarrollo)          │
│  • /auth/login, /auth/refresh                    │
│  • /appointments/* (CRUD completo)               │
│  • /workers/* (CRUD completo)                    │
│  • /services/* (CRUD completo)                   │
│  • /clients/* (CRUD completo)                    │
│  • /stats/* (Estadísticas y KPIs)                │
└────────────────────┬────────────────────────────┘
                     │
                     │ SQL Queries
                     ▼
┌─────────────────────────────────────────────────┐
│        DATABASE (MySQL / PostgreSQL)             │
│  ─────────────────────────────────────────────  │
│  ACTUAL: Supabase PostgreSQL (8 tablas)          │
│  • profiles (2 usuarios)                         │
│  • services (9 servicios)                        │
│  • workers (2 trabajadores)                      │
│  • clients (5 clientes)                          │
│  • appointments (9 citas)                        │
│  • conversations (3 conversaciones)              │
│  • messages (8 mensajes)                         │
│  • business_settings (1 configuración)           │
│  TOTAL: 39 registros con datos reales            │
│                                                  │
│  FUTURO: MySQL 8+ (Migración planificada)        │
└─────────────────────────────────────────────────┘
```

---

## 📊 Estado Actual del Proyecto

### ✅ Completado (Frontend)

```
Frontend 100% Funcional:
├── 🔐 Sistema de autenticación (Supabase Auth)
├── 👷 Dashboard del trabajador
│   ├── Vista "Mi Jornada" (citas del día)
│   ├── Mega-tarjeta de cita activa
│   ├── Lista de próximas citas
│   └── Acciones: Iniciar, Finalizar, Cancelar
├── 📅 Calendario del trabajador
│   ├── Vista semanal (7 días)
│   └── Vista mensual (cuadrícula)
├── 👨‍💼 Dashboard del administrador
│   ├── 6 KPIs en carrusel
│   ├── Mapa de calor de ocupación (3 vistas)
│   ├── Selector temporal (Hoy/Semana/Mes)
│   └── Bottom sheet con detalle de citas
├── 📅 Calendario del administrador
│   ├── Vista día (lista completa)
│   ├── Vista semana (7 tarjetas)
│   └── Vista mes (cuadrícula 7x6)
├── ✏️ Editor de citas (modal compartido)
├── 💇 Gestión de servicios (CRUD completo)
├── 👥 Gestión de personal (CRUD completo)
├── 👤 Gestión de clientes (CRUD completo)
├── 💬 Gestión de conversaciones (visualización)
└── ⚙️ Configuración del negocio

Total: 11 componentes + 8 tablas operativas
```

### 🚧 En Progreso (Backend)

```
Migración a Python + MySQL:
├── ⏳ Setup proyecto FastAPI
├── ⏳ Sistema de autenticación JWT custom
├── ⏳ Endpoints de citas (GET, POST, PATCH, DELETE)
├── ⏳ Endpoints de servicios (CRUD)
├── ⏳ Endpoints de trabajadores (CRUD)
├── ⏳ Endpoints de clientes (CRUD)
├── ⏳ Endpoint de estadísticas
├── ⏳ Endpoint de mapa de calor
└── ⏳ Despliegue en VPS Hostinger
```

---

## 👥 Roles del Sistema

### 1. **Admin (Administrador)**
```
Permisos: ACCESO TOTAL

Puede:
✅ Ver todas las citas de todos los trabajadores
✅ Crear, editar y eliminar citas
✅ Gestionar servicios (añadir, modificar, desactivar)
✅ Gestionar trabajadores (crear, editar, horarios)
✅ Gestionar clientes (ver historial, estadísticas)
✅ Ver KPIs y estadísticas del negocio
✅ Configurar ajustes del negocio
✅ Acceder a toda la analítica

Pantallas:
• Dashboard con KPIs y mapa de calor
• Calendario completo (día/semana/mes)
• Gestión de servicios
• Gestión de personal
• Gestión de clientes
• Conversaciones
• Configuración
```

### 2. **Worker (Trabajador)**
```
Permisos: LIMITADO A SUS DATOS

Puede:
✅ Ver solo SUS citas asignadas
✅ Confirmar llegada de clientes
✅ Iniciar y finalizar servicios
✅ Cancelar citas con motivo
✅ Ver su calendario personal
✅ Ver información de clientes de sus citas
❌ NO puede ver citas de otros trabajadores
❌ NO puede modificar servicios
❌ NO puede gestionar otros trabajadores
❌ NO puede ver estadísticas del negocio

Pantallas:
• Dashboard "Mi Jornada" (sus citas del día)
• Calendario personal (semana/mes)
```

---

## 🗄️ Base de Datos - Esquema Principal

### 8 Tablas Implementadas (Supabase PostgreSQL)

```
1. profiles          - Usuarios (2 registros)
2. services          - Servicios (9 registros)
3. workers           - Personal (2 registros)
4. clients           - Clientes (5 registros)
5. appointments      - Citas (9 registros)
6. conversations     - Conversaciones (3 registros)
7. messages          - Mensajes (8 registros)
8. business_settings - Configuración (1 registro)

TOTAL: 39 registros con datos reales
```

**Ver esquema completo:** `documentacion/03_MIGRACION_BASE_DATOS.md`

---

## 🔐 Seguridad - Row Level Security (RLS)

### Principios NO Negociables

```
1. ✅ RLS habilitado en TODAS las tablas
2. ✅ Políticas separadas por operación (SELECT, INSERT, UPDATE, DELETE)
3. ✅ Workers solo acceden a SUS datos
4. ✅ Admins tienen acceso completo
5. ❌ NUNCA usar USING (true) - anula la seguridad
6. ❌ NUNCA confiar en validaciones solo del frontend
7. ✅ Validar permisos en BACKEND siempre
8. ✅ Sanitizar todos los inputs
```

---

## 📚 Documentación Disponible

### Carpeta `documentacion/` (13 documentos)

#### 🔥 Para Nuevos en el Proyecto
```
PROMPT_EQUIPO_BACKEND.md     (20 KB) ⭐⭐⭐
PROMPT_EQUIPO_FRONTEND.md    (19 KB) ⭐⭐⭐
```

#### 📋 Documentación Técnica
```
00_RESUMEN_PARA_BACKEND.md       (13 KB)
01_ESTADO_ACTUAL.md              (34 KB)
02_API_ENDPOINTS.md              (21 KB) ⭐⭐⭐
03_MIGRACION_BASE_DATOS.md       (25 KB)
04_ARQUITECTURA.md               (28 KB)
05_PLAN_DESPLIEGUE.md            (19 KB)
06_GUIA_INTEGRACION.md           (17 KB)
07_ESTADO_SUPABASE_ACTUAL.md     (16 KB)
README.md                        (11 KB)
```

### Carpeta `.cursorrules/` (3 documentos)

```
.cursorrules.md              (este archivo) - Contexto general
backend-agent.mdc            (24 KB) - Reglas para backend
frontend-agent.mdc           (19 KB) - Reglas para frontend
```

---

## 🎯 Principios de Trabajo

### Para TODOS los Agentes

#### 1. **Lee la Documentación PRIMERO**
```
Antes de hacer CUALQUIER cambio:
1. Lee este documento (.cursorrules.md)
2. Lee el documento específico de tu área
   - Backend: .cursorrules/backend-agent.mdc
   - Frontend: .cursorrules/frontend-agent.mdc
3. Consulta la documentación técnica relevante
```

#### 2. **Coordina con el Otro Equipo**
```
Backend y Frontend DEBEN coordinarse sobre:
• Estructuras de datos (TypeScript interfaces)
• Formatos de respuesta API
• Códigos de error
• Nombres de campos
• Estados y sus valores

NUNCA asumas - SIEMPRE pregunta y confirma.
```

#### 3. **Sigue los Estándares**
```
• Mobile-First (frontend)
• Colores semánticos (frontend)
• RLS habilitado (backend)
• TypeScript tipado (frontend)
• Validación de inputs (ambos)
• Manejo de errores (ambos)
```

#### 4. **Testea ANTES de Reportar**
```
✅ Funciona en móvil (375px)
✅ Funciona en tablet (768px)
✅ Funciona en desktop (1024px+)
✅ Maneja errores correctamente
✅ Estados de carga funcionan
✅ RLS policies funcionan (backend)
✅ Sin errores en consola
```

---

## 🚀 Tu Siguiente Paso

### Si eres Backend Developer:
```
1. Lee .cursorrules/backend-agent.mdc
2. Lee documentacion/PROMPT_EQUIPO_BACKEND.md
3. Revisa documentacion/02_API_ENDPOINTS.md
4. ¡Empieza a implementar!
```

### Si eres Frontend Developer:
```
1. Lee .cursorrules/frontend-agent.mdc
2. Lee documentacion/PROMPT_EQUIPO_FRONTEND.md
3. Revisa documentacion/01_ESTADO_ACTUAL.md
4. ¡Empieza a diseñar!
```

---

## 🎓 Conceptos Clave

```
Mobile-First      → Todo se diseña primero para móvil
Colores Semánticos → Verde=éxito, Amarillo=pendiente, Rojo=error
Mega-Tarjetas     → Info importante ocupa 60% pantalla
Zona del Pulgar   → Acciones críticas abajo
RLS               → Seguridad a nivel de base de datos
Stateless Backend → JWT tokens, sin sesiones
API-First         → Contrato bien definido front-back
TypeScript        → Tipado fuerte, menos errores
```

---

## 📞 Contexto de Negocio

### Cliente Típico
```
Negocio: Peluquería familiar
Tamaño: 3 trabajadores + 1 admin
Citas/día: 15-25
Ticket medio: 35€

Problema:
"Gestiono con cuaderno y WhatsApp.
Pierdo clientes. No sé cuánto gano."

Solución AMO:
• Reservas online 24/7
• Dashboard para cada trabajador
• Estadísticas en tiempo real
• Sin llamadas perdidas
```

---

**Última actualización:** 27 de Noviembre de 2025
**Versión:** 0.8.0

---

**Recuerda:**
- 📱 Mobile-First SIEMPRE
- 🎨 Colores semánticos estrictos
- 🔐 RLS en todas las tablas
- 🤝 Coordinación entre equipos
- 📖 Leer documentación primero
- 🧪 Testear antes de reportar

**¡Bienvenido a AMO! 🚀**
