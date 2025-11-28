# Plataforma AMO - Frontend MVP
**Versión:** 0.5.0
**Estado:** ✅ Listo para integración con backend
**Última actualización:** 26 de Noviembre de 2025

---

## 🎯 Descripción

Plataforma SaaS para gestión de citas en negocios de servicios (peluquerías, clínicas, etc.) con enfoque mobile-first.

**Roles implementados:**
- 👨‍💼 Administrador - Dashboard, calendario, gestión de citas
- 👨‍🔧 Trabajador - Vista de jornada, calendario personal
- 👤 Cliente - *(Pendiente)*

---

## 📦 Estado Actual

### ✅ Completado

#### Autenticación:
- Login con email/password
- Gestión de sesiones con JWT
- Protección de rutas por rol
- ⚠️ **Temporal con Supabase** (debe migrarse a backend Python)

#### Dashboard Trabajador:
- Mega-tarjeta con cita actual
- Lista de próximas citas
- Botones de acciones (iniciar, finalizar, cancelar)
- Navegación a calendario

#### Calendario Trabajador:
- Vista semanal
- Vista mensual
- Navegación entre períodos
- Todas las citas visibles

#### Dashboard Administrador:
- 6 KPIs en carrusel (ingresos, carga, volumen, ticket medio, etc.)
- Selector de contexto temporal (hoy/semana/mes)
- Mapa de calor de ocupación con 3 vistas
- Sistema de colores semáforo (vacío → saturado)
- Click en bloques muestra detalle de citas
- Navegación inferior a 5 secciones

#### Calendario Administrador:
- Vista HOY con navegación día a día
- Vista SEMANA con navegación semanal
- Vista MES con cuadrícula completa
- 57+ citas de ejemplo distribuidas
- Indicadores visuales por día
- Modal de detalle para cada cita

#### Editor de Citas:
- Componente compartido y reutilizable
- Campos: cliente, servicio, trabajador, hora, duración, estado
- 12+ servicios predefinidos
- Guardado de cambios
- Cancelación con confirmación doble
- Usado en calendario y dashboard

#### Gestión de Servicios:
- CRUD completo de servicios
- 8 servicios de ejemplo precargados
- Filtrado por categoría (Corte, Coloración, Tratamiento, Barba, Peinado, Otros)
- Activar/desactivar servicios
- Editor modal con validación
- Sistema de colores por categoría
- Información: nombre, descripción, duración, precio, estado

#### Gestión de Personal:
- CRUD completo de trabajadores
- 4 trabajadores de ejemplo (Laura, Carlos, Miguel, María)
- Filtrado por estado (activos/inactivos/todos)
- Editor con 3 secciones: info básica, especialidades, horario
- Gestión de especialidades (10 opciones disponibles)
- Horario semanal personalizable (día por día)
- Roles: Trabajador y Administrador
- Información: nombre, email, teléfono, fecha ingreso, días trabajados

### 📊 Datos Mock:
- 57+ citas de ejemplo en noviembre
- 4 trabajadores (Laura, Carlos, Miguel, María)
- 12+ servicios (cortes, tintes, mechas, etc.)
- Estadísticas de ejemplo en dashboard
- Mapa de calor con datos simulados

---

## 📚 Documentación Completa

**📂 Carpeta: `/documentacion/`**

### Para el Equipo Backend:
1. **[00_RESUMEN_PARA_BACKEND.md](./documentacion/00_RESUMEN_PARA_BACKEND.md)** ⭐ LEER PRIMERO
   - Resumen ejecutivo de lo que necesita el backend
   - Prioridades de implementación
   - Checklist completo

2. **[02_API_ENDPOINTS.md](./documentacion/02_API_ENDPOINTS.md)** ⭐ CRÍTICO
   - Especificación COMPLETA de todos los endpoints
   - Request/Response con ejemplos JSON
   - Autenticación, permisos, validaciones

3. **[03_MIGRACION_BASE_DATOS.md](./documentacion/03_MIGRACION_BASE_DATOS.md)**
   - Esquema completo de MySQL
   - Tablas, relaciones, índices
   - Scripts SQL

### Para el Equipo Frontend:
4. **[01_ESTADO_ACTUAL.md](./documentacion/01_ESTADO_ACTUAL.md)**
   - Estado completo del frontend
   - Todos los componentes implementados
   - Limitaciones y próximos pasos

5. **[06_GUIA_INTEGRACION.md](./documentacion/06_GUIA_INTEGRACION.md)**
   - Cómo conectar frontend con backend
   - Ejemplos de código TypeScript
   - Servicios de datos, manejo de errores

### Para DevOps:
6. **[04_ARQUITECTURA.md](./documentacion/04_ARQUITECTURA.md)**
   - Arquitectura del sistema completo

7. **[05_PLAN_DESPLIEGUE.md](./documentacion/05_PLAN_DESPLIEGUE.md)**
   - Plan de despliegue en VPS Hostinger

### Índice:
8. **[README.md](./documentacion/README.md)**
   - Índice completo de toda la documentación
   - Rutas rápidas por rol

---

## 🚀 Inicio Rápido

### Prerrequisitos:
```bash
Node.js 18+
npm o yarn
```

### Instalación:

```bash
# Clonar el repositorio
git clone <url-del-repo>
cd project

# Instalar dependencias
npm install

# Configurar variables de entorno
cp .env.example .env
# Editar .env con tus credenciales de Supabase (temporal)

# Iniciar en desarrollo
npm run dev
```

### Usuarios de Prueba:

Ver archivo `CREAR_USUARIOS.md` para crear usuarios en Supabase.

**Ejemplo:**
```
Email: admin@amo.com
Password: admin123
Rol: admin
```

```
Email: worker@amo.com
Password: worker123
Rol: worker
```

---

## 📁 Estructura del Proyecto

```
project/
├── src/
│   ├── components/
│   │   ├── Login.tsx              # Pantalla de login
│   │   ├── WorkerHome.tsx         # Dashboard trabajador
│   │   ├── WorkerCalendar.tsx     # Calendario trabajador
│   │   ├── AdminDashboard.tsx     # Dashboard admin + mapa calor
│   │   ├── AdminCalendar.tsx      # Calendario admin (3 vistas)
│   │   ├── AppointmentEditor.tsx  # Editor de citas (compartido)
│   │   ├── ServicesManager.tsx    # Gestión de servicios (CRUD)
│   │   └── TeamManager.tsx        # Gestión de personal (CRUD + horarios)
│   ├── contexts/
│   │   └── AuthContext.tsx        # Autenticación
│   ├── lib/
│   │   └── supabase.ts            # Cliente Supabase (temporal)
│   ├── App.tsx                    # Routing
│   └── main.tsx                   # Entry point
├── documentacion/                 # 📚 8 documentos técnicos
│   ├── README.md                  # Índice
│   ├── 00_RESUMEN_PARA_BACKEND.md
│   ├── 01_ESTADO_ACTUAL.md
│   ├── 02_API_ENDPOINTS.md
│   ├── 03_MIGRACION_BASE_DATOS.md
│   ├── 04_ARQUITECTURA.md
│   ├── 05_PLAN_DESPLIEGUE.md
│   └── 06_GUIA_INTEGRACION.md
├── supabase/migrations/           # Migraciones BD (temporal)
├── dist/                          # Build de producción
├── package.json
├── vite.config.ts
└── tailwind.config.js
```

---

## 🛠️ Scripts Disponibles

```bash
# Desarrollo
npm run dev          # Iniciar servidor de desarrollo (puerto 5173)

# Producción
npm run build        # Compilar para producción
npm run preview      # Previsualizar build de producción

# Código
npm run lint         # Ejecutar ESLint
npm run typecheck    # Verificar tipos TypeScript
```

---

## 🎨 Stack Tecnológico

### Frontend (Implementado):
- **React 18** - Library UI
- **TypeScript 5** - Lenguaje
- **Vite 5** - Build tool
- **Tailwind CSS 3** - Estilos
- **Lucide React** - Iconografía
- **Supabase Client** - Auth temporal (debe eliminarse)

### Backend (Por implementar):
- **Python** - Lenguaje (FastAPI recomendado)
- **MySQL 8+** - Base de datos
- **JWT** - Autenticación
- **VPS Hostinger** - Hosting

---

## 🔗 Endpoints que Consume el Frontend

### Autenticación:
- `POST /auth/login`
- `POST /auth/logout`
- `POST /auth/refresh`
- `GET /users/me`

### Trabajador:
- `GET /appointments/worker/today`
- `GET /appointments/worker/week`
- `GET /appointments/worker/month`
- `PATCH /appointments/:id/start`
- `PATCH /appointments/:id/complete`
- `PATCH /appointments/:id/cancel`

### Administrador:
- `GET /appointments/admin/all`
- `GET /stats/dashboard`
- `GET /stats/occupancy`
- `POST /appointments`
- `PATCH /appointments/:id`
- `DELETE /appointments/:id`
- `GET /services` - Lista de servicios
- `POST /services` - Crear servicio
- `PATCH /services/:id` - Actualizar servicio
- `DELETE /services/:id` - Eliminar servicio
- `GET /users?role=worker,admin` - Lista de personal
- `POST /users` - Crear trabajador
- `PATCH /users/:id` - Actualizar trabajador
- `DELETE /users/:id` - Eliminar trabajador

**Ver especificación completa:** `documentacion/02_API_ENDPOINTS.md`

---

## ⚠️ Importante para el Backend

1. **El frontend está 100% listo** con datos mock
2. **Todos los endpoints están documentados** en detalle
3. **Las estructuras JSON están definidas** exactamente
4. **El backend debe devolver** las mismas estructuras
5. **CORS debe estar configurado** para el origen del frontend
6. **JWT debe incluir** `role` en el payload
7. **Supabase Auth debe ser reemplazado** por JWT custom

---

## 🚀 Próximos Pasos

### Backend (Prioridad Alta):
1. Implementar sistema de autenticación JWT
2. Crear esquema de base de datos MySQL
3. Implementar CRUD de citas
4. Implementar endpoints de trabajador
5. Implementar endpoints de administrador
6. Implementar endpoint de estadísticas
7. Implementar endpoint de mapa de calor

### Frontend (Prioridad Media):
1. Conectar con backend real (ver guía de integración)
2. Implementar módulo de Configuración
3. Implementar gestión de clientes
4. Añadir vista de clientes (reservas online)
5. Informes y estadísticas avanzadas

### Despliegue (Prioridad Baja):
1. Configurar VPS en Hostinger
2. Desplegar backend
3. Desplegar frontend
4. Configurar dominio y SSL

---

## 📊 Métricas del Proyecto

- **Componentes:** 9 componentes React
- **Líneas de código:** ~3,800 (frontend)
- **Documentos técnicos:** 8 archivos markdown
- **Build size:** ~375 KB (101 KB gzipped)
- **Progreso estimado:** 70% (MVP frontend con citas + servicios + personal)

---

## 📝 Licencia

Proyecto privado - Todos los derechos reservados

---

## 👥 Equipo

- **Frontend:** Desarrollado y documentado
- **Backend:** Por implementar
- **Diseño UX/UI:** Según documentos externos

---

## 📞 Soporte

Para cualquier duda:
1. Revisa la documentación en `/documentacion/`
2. Lee el documento específico según tu rol
3. Consulta los ejemplos de código en la guía de integración

---

**Frontend Ready ✅ | Backend Pending ⏳ | Documentation Complete 📚**

¡Listo para integración!
