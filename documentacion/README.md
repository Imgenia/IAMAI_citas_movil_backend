# Documentación Técnica - Plataforma AMO
**Versión Frontend:** 0.8.0 (Frontend Completo + Base de Datos Funcional)
**Última actualización:** 26 de Noviembre de 2025

---

## 🎯 NUEVOS: Prompts para Equipos

### 🔥 [PROMPT_EQUIPO_BACKEND.md](./PROMPT_EQUIPO_BACKEND.md)
**⭐⭐⭐ DOCUMENTO PRINCIPAL PARA BACKEND ⭐⭐⭐**

**Contexto completo del proyecto para el equipo backend:**
- De dónde viene el proyecto y su evolución
- Filosofía y principios fundamentales
- Estado actual detallado (8 tablas operativas con 39 registros)
- Claves fundamentales del negocio
- Checklist completo de implementación
- Errores comunes a evitar
- Stack tecnológico recomendado

**Audiencia:** Desarrolladores backend, nuevos miembros del equipo
**Tiempo de lectura:** 30 minutos
**Formato:** Prompt estilo onboarding completo

---

### 🎨 [PROMPT_EQUIPO_FRONTEND.md](./PROMPT_EQUIPO_FRONTEND.md)
**⭐⭐⭐ DOCUMENTO PRINCIPAL PARA FRONTEND ⭐⭐⭐**

**Contexto completo del proyecto para el equipo frontend:**
- Historia y evolución del proyecto
- Filosofía de diseño mobile-first
- Estado actual de los 8 componentes
- Sistema de diseño y colores semánticos
- Guía de integración con backend Python
- Checklist de migración desde Supabase
- Componentes reutilizables

**Audiencia:** Desarrolladores frontend, diseñadores, nuevos miembros
**Tiempo de lectura:** 25 minutos
**Formato:** Prompt estilo onboarding completo

---

## 📚 Índice de Documentos

### 🚀 Para Empezar

#### [00_RESUMEN_PARA_BACKEND.md](./00_RESUMEN_PARA_BACKEND.md)
**⭐ RESUMEN EJECUTIVO ⭐**

Resumen ejecutivo para el equipo backend con:
- Lo que ya está hecho en el frontend
- Lo que necesita implementarse en el backend
- Prioridades de desarrollo
- Checklist completo

**Audiencia:** Equipo backend, Project Managers
**Tiempo de lectura:** 10 minutos
**Nota:** Ver PROMPT_EQUIPO_BACKEND.md para contexto completo

---

### 📖 Documentación Completa

#### [01_ESTADO_ACTUAL.md](./01_ESTADO_ACTUAL.md)
Estado completo del frontend con:
- Todas las funcionalidades implementadas
- Componentes React desarrollados
- Estructura del proyecto
- Limitaciones conocidas
- Próximos pasos

**Audiencia:** Todo el equipo técnico
**Tiempo de lectura:** 20 minutos

---

#### [02_API_ENDPOINTS.md](./02_API_ENDPOINTS.md)
**⭐ DOCUMENTO CRÍTICO ⭐**

Especificación COMPLETA de la API REST:
- Todos los endpoints necesarios
- Request/Response con ejemplos JSON
- Autenticación JWT
- Permisos por rol
- Códigos de estado HTTP
- Validaciones

**Audiencia:** Desarrolladores backend, frontend
**Tiempo de lectura:** 30 minutos

---

#### [03_MIGRACION_BASE_DATOS.md](./03_MIGRACION_BASE_DATOS.md)
Esquema completo de la base de datos MySQL:
- Todas las tablas necesarias
- Relaciones entre tablas
- Índices y constraints
- Scripts SQL
- Migración desde Supabase

**Audiencia:** Desarrolladores backend, DBAs
**Tiempo de lectura:** 15 minutos

---

#### [04_ARQUITECTURA.md](./04_ARQUITECTURA.md)
Arquitectura del sistema:
- Diagrama de componentes
- Flujo de datos
- Separación frontend/backend
- Tecnologías utilizadas
- Decisiones de diseño

**Audiencia:** Arquitectos, desarrolladores senior
**Tiempo de lectura:** 15 minutos

---

#### [05_PLAN_DESPLIEGUE.md](./05_PLAN_DESPLIEGUE.md)
Plan de despliegue en producción:
- Configuración del servidor VPS
- Despliegue del backend Python
- Despliegue del frontend estático
- Configuración de dominio y SSL
- Monitoreo y mantenimiento

**Audiencia:** DevOps, administradores de sistemas
**Tiempo de lectura:** 20 minutos

---

#### [06_GUIA_INTEGRACION.md](./06_GUIA_INTEGRACION.md)
Guía práctica de integración frontend-backend:
- Cómo conectar frontend con backend
- Ejemplos de código TypeScript
- Servicios de datos
- Manejo de errores
- Testing de integración
- Checklist paso a paso

**Audiencia:** Desarrolladores frontend y backend
**Tiempo de lectura:** 25 minutos

---

#### [07_ESTADO_SUPABASE_ACTUAL.md](./07_ESTADO_SUPABASE_ACTUAL.md)
**⭐ NUEVO - ESTADO ACTUAL ⭐**

Documento detallado del estado actual con Supabase:
- Tablas implementadas (profiles, services, workers)
- Datos reales en base de datos
- Integración frontend completada
- Guía de migración a MySQL
- Scripts de ejemplo

**Audiencia:** Todo el equipo técnico
**Tiempo de lectura:** 15 minutos

---

## 🎯 Rutas Rápidas por Rol

### 🆕 Si eres NUEVO en el Proyecto (Backend):
1. **EMPIEZA AQUÍ:** Lee **`PROMPT_EQUIPO_BACKEND.md`** (30 min) ⭐⭐⭐
2. Estudia **`02_API_ENDPOINTS.md`** (30 min) ⭐
3. Revisa **`03_MIGRACION_BASE_DATOS.md`** (15 min)
4. Consulta **`06_GUIA_INTEGRACION.md`** cuando integres (25 min)

**Total:** ~1.75 horas para contexto completo + implementación

---

### 🆕 Si eres NUEVO en el Proyecto (Frontend):
1. **EMPIEZA AQUÍ:** Lee **`PROMPT_EQUIPO_FRONTEND.md`** (25 min) ⭐⭐⭐
2. Estudia **`01_ESTADO_ACTUAL.md`** (20 min)
3. Revisa **`02_API_ENDPOINTS.md`** (30 min)
4. Consulta **`06_GUIA_INTEGRACION.md`** (25 min) ⭐

**Total:** ~1.5 horas para contexto completo + integración

---

### Si YA conoces el Proyecto (Backend Developer):
1. Lee **`00_RESUMEN_PARA_BACKEND.md`** (10 min)
2. Estudia **`02_API_ENDPOINTS.md`** (30 min) ⭐
3. Revisa **`03_MIGRACION_BASE_DATOS.md`** (15 min)
4. Consulta **`06_GUIA_INTEGRACION.md`** cuando integres (25 min)

**Total:** ~1.5 horas

---

### Si YA conoces el Proyecto (Frontend Developer):
1. Lee **`01_ESTADO_ACTUAL.md`** (20 min)
2. Estudia **`02_API_ENDPOINTS.md`** (30 min)
3. Revisa **`06_GUIA_INTEGRACION.md`** (25 min) ⭐

**Total:** ~1.25 horas

---

### Si eres Project Manager:
1. Lee **`00_RESUMEN_PARA_BACKEND.md`** (10 min) ⭐
2. Revisa **`01_ESTADO_ACTUAL.md`** secciones "Resumen" y "Próximos Pasos" (10 min)
3. Consulta **`05_PLAN_DESPLIEGUE.md`** para timeline (20 min)

**Total:** ~40 minutos

---

### Si eres DevOps:
1. Lee **`04_ARQUITECTURA.md`** (15 min)
2. Estudia **`05_PLAN_DESPLIEGUE.md`** (20 min) ⭐
3. Revisa **`02_API_ENDPOINTS.md`** sección "Rate Limiting" (5 min)

**Total:** ~40 minutos

---

## 📊 Estado del Proyecto

### ✅ Completado (Frontend):
- Sistema de autenticación (temporal con Supabase)
- Dashboard del trabajador con citas del día
- Calendario del trabajador (semana + mes)
- Dashboard del administrador con KPIs
- Mapa de calor de ocupación
- Calendario del administrador (hoy/semana/mes)
- Editor de citas completo
- **NUEVO:** Gestión de Servicios (CRUD completo con Supabase)
- **NUEVO:** Gestión de Personal (CRUD completo con Supabase)
- **NUEVO:** 8 servicios reales en base de datos
- **NUEVO:** 2 trabajadores con servicios y horarios múltiples turnos
- 57+ citas de ejemplo
- Diseño mobile-first responsive

### 🚧 En Progreso:
- Documentación completa ✅
- Preparación para integración con backend ✅

### ⏳ Pendiente:
- Backend Python con API REST
- Migración de Supabase a MySQL
- Integración frontend con backend Python
- Módulo de Clientes (CRUD)
- Módulo de Configuración
- Vista de clientes (reservas online)
- Sistema de notificaciones
- Tabla appointments en base de datos real

---

## 🔍 Búsqueda Rápida

### Buscar información sobre:

**Autenticación:**
- Documento: `02_API_ENDPOINTS.md` > Sección "Autenticación"
- Documento: `06_GUIA_INTEGRACION.md` > Paso 3

**Citas (Appointments):**
- Documento: `02_API_ENDPOINTS.md` > Sección "Citas"
- Documento: `06_GUIA_INTEGRACION.md` > Paso 4

**Base de Datos:**
- Documento: `03_MIGRACION_BASE_DATOS.md`

**Estadísticas:**
- Documento: `02_API_ENDPOINTS.md` > Sección "Estadísticas"

**Mapa de Calor:**
- Documento: `02_API_ENDPOINTS.md` > "GET /stats/occupancy"
- Documento: `00_RESUMEN_PARA_BACKEND.md` > Sección 4

**Despliegue:**
- Documento: `05_PLAN_DESPLIEGUE.md`

**Ejemplos de Código:**
- Documento: `06_GUIA_INTEGRACION.md` (muchos ejemplos TypeScript)

---

## 📞 Información de Contacto

### Stack Tecnológico

**Frontend (Implementado):**
- React 18 + TypeScript
- Vite 5.4
- Tailwind CSS 3.4
- Lucide React (iconos)

**Backend (Por implementar):**
- Python (FastAPI recomendado)
- MySQL 8+
- JWT para autenticación

**Hosting:**
- VPS en Hostinger

---

## 🎓 Convenciones

### Formato de Fechas:
- ISO 8601: `2025-11-26`
- Timestamps: `2025-11-26T14:30:00Z`

### Formato de Horas:
- 24 horas: `14:30:00`

### Estados de Citas:
- `pending` - Pendiente de confirmar
- `confirmed` - Confirmada
- `in_progress` - En curso
- `completed` - Completada
- `cancelled` - Cancelada

### Roles de Usuario:
- `admin` - Administrador (acceso total)
- `worker` - Trabajador (sus propias citas)
- `client` - Cliente (sus propias reservas)

### Colores Semánticos:
- Verde (#10B981) - Confirmada, éxito
- Amarillo (#F59E0B) - Pendiente, advertencia
- Rojo (#EF4444) - Cancelada, error
- Azul (#2563EB) - Completada, información

---

## 📝 Glosario

- **AMO**: Nombre de la plataforma
- **Appointment**: Cita reservada
- **KPI**: Key Performance Indicator (métrica clave)
- **RLS**: Row Level Security (Supabase)
- **JWT**: JSON Web Token (autenticación)
- **MVP**: Minimum Viable Product
- **API**: Application Programming Interface
- **CRUD**: Create, Read, Update, Delete
- **PWA**: Progressive Web App

---

## 🔄 Versionado

### Versión 0.7.0 (Actual) - 26 Nov 2025
- ✅ Frontend MVP completo
- ✅ Gestión de Servicios y Personal
- ✅ Integración real con Supabase
- ✅ Horarios con múltiples turnos
- ✅ Documentación completa actualizada
- ✅ Listo para migración a backend Python

### Versión 1.0.0 (Objetivo) - TBD
- Backend implementado
- Integración completa
- Despliegue en producción
- Datos reales desde MySQL

---

## ⚠️ Notas Importantes

1. **El frontend está 100% funcional** con Supabase (PostgreSQL)
2. **Servicios y Personal ya usan base de datos real** (no son mock)
3. **Todos los endpoints están documentados** en detalle
4. **La estructura de JSON está definida y probada** en Supabase
5. **El backend debe replicar exactamente** las estructuras de Supabase
6. **La autenticación actual es temporal** (Supabase Auth)
7. **Todo debe migrarse a Python + MySQL** manteniendo misma estructura
8. **Ya existen 8 servicios y 2 trabajadores** en base de datos
9. **Ver documento 07_ESTADO_SUPABASE_ACTUAL.md** para detalles

---

## 🎯 Objetivo Final

**Frontend React + Backend Python + MySQL = Plataforma AMO en Producción**

El frontend está listo. Solo falta implementar el backend según esta documentación.

---

## 📚 Documentos Externos

Estos documentos de diseño están fuera del repositorio:

1. `00_Reflexiones de la plataforma AMO_v01.docx` - Visión del negocio
2. `01_Estudio de pantallas_El proyecto detallado.docx` - Flujos de usuario
3. `02_Informe marco.docx` - **⭐ PRINCIPAL**: Especificaciones UX/UI completas
4. `03_Plan de implementacion.docx` - Estrategia de desarrollo por fases

---

**¿Dudas? Revisa el documento correspondiente según tu rol arriba.**

**¡Buena suerte con el desarrollo!** 🚀
