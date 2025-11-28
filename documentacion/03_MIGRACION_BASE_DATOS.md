# Guía de Migración de Base de Datos
**Supabase (PostgreSQL) → MySQL 8+**
**Última actualización:** 26 de Noviembre de 2025

---

## 📋 Resumen Ejecutivo

Este documento guía la migración del esquema de base de datos desde Supabase (PostgreSQL) a MySQL para el backend Python en el VPS de Hostinger.

**Estado actual:** 8 tablas operativas en Supabase PostgreSQL con 39 registros de datos reales
**Estado objetivo:** Esquema completo en MySQL 8+ con todas las tablas y datos migrados

---

## 🗄️ Esquema Actual en Supabase

**Estado:** ✅ 8 tablas implementadas y operativas con RLS
**Migraciones aplicadas:** 10 migraciones
**Datos:** 39 registros totales

### 1. Tabla: `profiles` (Autenticación)

```sql
-- PostgreSQL (Supabase)
CREATE TABLE profiles (
  id uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  email text NOT NULL,
  role text NOT NULL CHECK (role IN ('admin', 'worker')),
  full_name text,
  created_at timestamptz DEFAULT now() NOT NULL,
  updated_at timestamptz DEFAULT now() NOT NULL
);

CREATE INDEX profiles_email_idx ON profiles(email);
CREATE INDEX profiles_role_idx ON profiles(role);
```

**Registros actuales:** 2 usuarios

### 2. Tabla: `services` (Servicios)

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

**Registros actuales:** 9 servicios

### 3. Tabla: `workers` (Personal)

```sql
CREATE TABLE workers (
  id uuid PRIMARY KEY REFERENCES auth.users(id),
  name text NOT NULL,
  email text UNIQUE NOT NULL,
  phone text,
  role text CHECK (role IN ('admin', 'worker')),
  service_ids uuid[] DEFAULT '{}',
  schedule jsonb,
  active boolean DEFAULT true,
  hire_date date DEFAULT CURRENT_DATE,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);
```

**Registros actuales:** 2 trabajadores

### 4. Tabla: `clients` (Clientes)

```sql
CREATE TABLE clients (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL,
  phone text,
  email text,
  address text,
  telegram_username text,
  telegram_id text,
  client_type text DEFAULT 'nuevo',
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

**Registros actuales:** 5 clientes

### 5. Tabla: `appointments` (Citas)

```sql
CREATE TABLE appointments (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  client_id uuid REFERENCES clients(id),
  service_id uuid REFERENCES services(id),
  worker_id uuid REFERENCES workers(id),
  appointment_date date NOT NULL,
  start_time time NOT NULL,
  end_time time NOT NULL,
  status text DEFAULT 'pending',
  assignment_mode text DEFAULT 'automatic',
  channel text,
  internal_notes text,
  cancellation_reason text,
  cancelled_at timestamptz,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

CREATE INDEX idx_appointments_date ON appointments(appointment_date);
CREATE INDEX idx_appointments_worker_date ON appointments(worker_id, appointment_date);
CREATE INDEX idx_appointments_client ON appointments(client_id);
```

**Registros actuales:** 9 citas

### 6. Tabla: `conversations` (Conversaciones)

```sql
CREATE TABLE conversations (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  client_id uuid REFERENCES clients(id),
  channel text,
  status text DEFAULT 'active',
  last_message_at timestamptz DEFAULT now(),
  sentiment text DEFAULT 'neutral',
  last_intent text,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);
```

**Registros actuales:** 3 conversaciones

### 7. Tabla: `messages` (Mensajes)

```sql
CREATE TABLE messages (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  conversation_id uuid REFERENCES conversations(id),
  sender_type text,
  content text NOT NULL,
  sentiment text DEFAULT 'neutral',
  intent text,
  metadata jsonb DEFAULT '{}',
  sent_at timestamptz DEFAULT now(),
  created_at timestamptz DEFAULT now()
);
```

**Registros actuales:** 8 mensajes

### 8. Tabla: `business_settings` (Configuración)

```sql
CREATE TABLE business_settings (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  business_name text DEFAULT 'Mi Negocio',
  email text,
  phone text,
  website text,
  address text,
  description text,
  schedule jsonb,
  cancellation_hours integer DEFAULT 24,
  cancellation_unit text DEFAULT 'hours',
  appointment_flow text DEFAULT 'automatic',
  notifications jsonb,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);
```

**Registros actuales:** 1 configuración

---

## 🎯 Esquema Objetivo en MySQL

### 1. Tabla: `users`

```sql
-- MySQL 8+
CREATE TABLE users (
  id CHAR(36) PRIMARY KEY DEFAULT (UUID()),
  email VARCHAR(255) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  role ENUM('admin', 'worker', 'client') NOT NULL DEFAULT 'client',
  full_name VARCHAR(255),
  phone VARCHAR(20),
  avatar_url VARCHAR(512),
  active BOOLEAN NOT NULL DEFAULT TRUE,
  email_verified BOOLEAN NOT NULL DEFAULT FALSE,
  last_login_at DATETIME,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

  INDEX idx_email (email),
  INDEX idx_role (role),
  INDEX idx_active (active)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
```

**Notas:**
- `id` usa UUID v4 (CHAR(36) para compatibilidad)
- `password_hash` almacena bcrypt hash (nunca texto plano)
- `role` ahora incluye 'client' para usuarios finales
- `updated_at` se actualiza automáticamente con triggers

---

### 2. Tabla: `clients`

```sql
CREATE TABLE clients (
  id CHAR(36) PRIMARY KEY DEFAULT (UUID()),
  user_id CHAR(36) UNIQUE,
  name VARCHAR(255) NOT NULL,
  email VARCHAR(255),
  phone VARCHAR(20),
  address TEXT,
  telegram_username VARCHAR(100),
  telegram_id VARCHAR(100),
  client_type ENUM('nuevo', 'ocasional', 'recurrente', 'vip') NOT NULL DEFAULT 'nuevo',
  preferred_worker_id CHAR(36),
  preferred_channel ENUM('whatsapp', 'telegram', 'phone', 'app') DEFAULT 'whatsapp',
  notes TEXT,
  total_appointments INT NOT NULL DEFAULT 0,
  completed_appointments INT NOT NULL DEFAULT 0,
  total_revenue DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
  last_visit_date DATE,
  active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL,
  FOREIGN KEY (preferred_worker_id) REFERENCES workers(id) ON DELETE SET NULL,
  INDEX idx_name (name),
  INDEX idx_email (email),
  INDEX idx_phone (phone),
  INDEX idx_client_type (client_type),
  INDEX idx_active (active)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
```

**Notas:**
- `user_id` es opcional (clientes pueden existir sin cuenta)
- `client_type` para segmentación de clientes
- `preferred_channel` para comunicación preferida
- Soporte para Telegram y WhatsApp
- Estadísticas de citas y revenue automatizadas con triggers

---

### 3. Tabla: `services`

```sql
CREATE TABLE services (
  id CHAR(36) PRIMARY KEY DEFAULT (UUID()),
  name VARCHAR(255) NOT NULL,
  description TEXT,
  duration_minutes INT NOT NULL,
  price DECIMAL(10, 2) NOT NULL,
  category VARCHAR(100),
  active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

  INDEX idx_name (name),
  INDEX idx_active (active),
  INDEX idx_category (category)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
```

---

### 4. Tabla: `workers`

```sql
CREATE TABLE workers (
  id CHAR(36) PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  email VARCHAR(255) UNIQUE NOT NULL,
  phone VARCHAR(20),
  role ENUM('admin', 'worker') NOT NULL,
  service_ids JSON,  -- Array de UUIDs de servicios
  schedule JSON,     -- Horario semanal con múltiples turnos
  active BOOLEAN NOT NULL DEFAULT TRUE,
  hire_date DATE,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

  FOREIGN KEY (id) REFERENCES users(id) ON DELETE CASCADE,
  INDEX idx_email (email),
  INDEX idx_active (active),
  INDEX idx_role (role)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
```

**Estructura de schedule (JSON):**
```json
{
  "monday": {
    "active": true,
    "shifts": [
      {"start": "09:00", "end": "13:00"},
      {"start": "16:00", "end": "20:00"}
    ]
  },
  "tuesday": { "active": true, "shifts": [...] },
  ...
}
```

---

### 5. Tabla: `appointments`

```sql
CREATE TABLE appointments (
  id CHAR(36) PRIMARY KEY DEFAULT (UUID()),
  worker_id CHAR(36) NOT NULL,
  client_id CHAR(36) NOT NULL,
  service_id CHAR(36) NOT NULL,
  appointment_date DATE NOT NULL,
  start_time TIME NOT NULL,
  end_time TIME NOT NULL,
  status ENUM('pending', 'confirmed', 'completed', 'cancelled') NOT NULL DEFAULT 'pending',
  assignment_mode ENUM('automatic', 'manual') DEFAULT 'automatic',
  channel ENUM('presencial', 'telefono', 'whatsapp', 'telegram', 'app', 'otro'),
  internal_notes TEXT,
  cancellation_reason TEXT,
  cancelled_at DATETIME,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

  FOREIGN KEY (worker_id) REFERENCES workers(id) ON DELETE RESTRICT,
  FOREIGN KEY (client_id) REFERENCES clients(id) ON DELETE RESTRICT,
  FOREIGN KEY (service_id) REFERENCES services(id) ON DELETE RESTRICT,

  INDEX idx_worker_date (worker_id, appointment_date),
  INDEX idx_client_date (client_id, appointment_date),
  INDEX idx_date (appointment_date),
  INDEX idx_status (status),
  INDEX idx_worker_status_date (worker_id, status, appointment_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
```

**Notas:**
- Campo `appointment_date` (no `date`) para consistencia con Supabase
- `assignment_mode` indica si fue asignación automática o manual
- `channel` registra el origen de la cita
- Índices optimizados para consultas frecuentes

---

### 6. Tabla: `conversations`

```sql
CREATE TABLE conversations (
  id CHAR(36) PRIMARY KEY DEFAULT (UUID()),
  client_id CHAR(36) NOT NULL,
  channel ENUM('whatsapp', 'telegram', 'email', 'app') NOT NULL,
  status ENUM('active', 'resolved', 'archived') DEFAULT 'active',
  last_message_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  sentiment ENUM('positive', 'neutral', 'negative') DEFAULT 'neutral',
  last_intent VARCHAR(100),
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

  FOREIGN KEY (client_id) REFERENCES clients(id) ON DELETE CASCADE,
  INDEX idx_client_id (client_id),
  INDEX idx_status (status),
  INDEX idx_channel (channel),
  INDEX idx_last_message (last_message_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
```

**Notas:**
- Para integración futura con IA conversacional
- `sentiment` para análisis de satisfacción
- `last_intent` almacena última intención detectada

---

### 7. Tabla: `messages`

```sql
CREATE TABLE messages (
  id CHAR(36) PRIMARY KEY DEFAULT (UUID()),
  conversation_id CHAR(36) NOT NULL,
  sender_type ENUM('client', 'iamai') NOT NULL,
  content TEXT NOT NULL,
  sentiment ENUM('positive', 'neutral', 'negative') DEFAULT 'neutral',
  intent VARCHAR(100),
  metadata JSON DEFAULT '{}',
  sent_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

  FOREIGN KEY (conversation_id) REFERENCES conversations(id) ON DELETE CASCADE,
  INDEX idx_conversation_id (conversation_id),
  INDEX idx_sent_at (sent_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
```

**Notas:**
- `sender_type`: 'client' o 'iamai' (IA del sistema)
- `metadata` para información adicional (archivos adjuntos, etc.)
- Optimizado para cargar conversaciones completas

---

### 8. Tabla: `business_settings`

```sql
CREATE TABLE business_settings (
  id CHAR(36) PRIMARY KEY DEFAULT (UUID()),
  business_name VARCHAR(255) DEFAULT 'Mi Negocio',
  email VARCHAR(255),
  phone VARCHAR(20),
  website VARCHAR(255),
  address TEXT,
  description TEXT,
  schedule JSON,  -- Horario del negocio con múltiples turnos por día
  cancellation_hours INT DEFAULT 24,
  cancellation_unit ENUM('minutes', 'hours', 'days') DEFAULT 'hours',
  appointment_flow ENUM('automatic', 'manual') DEFAULT 'automatic',
  notifications JSON,  -- Configuración de notificaciones por canal
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
```

**Estructura de schedule (JSON):**
```json
{
  "monday": {
    "active": true,
    "shifts": [{"start": "09:00", "end": "20:00"}]
  },
  "saturday": {
    "active": true,
    "shifts": [{"start": "09:00", "end": "14:00"}]
  },
  "sunday": {
    "active": false,
    "shifts": []
  }
}
```

**Estructura de notifications (JSON):**
```json
{
  "whatsapp": {
    "new_appointment": true,
    "cancelled_appointment": true,
    "high_workload": true
  },
  "app": {
    "daily_summary": true,
    "vip_booking": true
  }
}
```

**Notas:**
- Solo debe existir 1 fila (configuración global del negocio)
- `cancellation_hours` + `cancellation_unit` definen política de cancelación
- `appointment_flow` controla si citas requieren aprobación manual

---

### 9. Tabla: `refresh_tokens`

```sql
CREATE TABLE refresh_tokens (
  id CHAR(36) PRIMARY KEY DEFAULT (UUID()),
  user_id CHAR(36) NOT NULL,
  token VARCHAR(512) NOT NULL UNIQUE,
  expires_at DATETIME NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  INDEX idx_user_id (user_id),
  INDEX idx_token (token),
  INDEX idx_expires_at (expires_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
```

**Notas:**
- Almacena refresh tokens para renovación de JWT
- Limpiar tokens expirados periódicamente (cron job)

---

### 7. Tabla: `token_blacklist` (opcional pero recomendado)

```sql
CREATE TABLE token_blacklist (
  id INT PRIMARY KEY AUTO_INCREMENT,
  token_jti VARCHAR(255) NOT NULL UNIQUE,
  expires_at DATETIME NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

  INDEX idx_token_jti (token_jti),
  INDEX idx_expires_at (expires_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
```

**Notas:**
- Invalida tokens antes de su expiración (logout, cambio de password)
- `token_jti` es el JWT ID (claim `jti`)
- Limpiar tokens expirados diariamente

---

## 🔄 Migración de Datos Existentes

### Paso 1: Exportar datos de Supabase

```sql
-- PostgreSQL (Supabase)
COPY (
  SELECT
    id,
    email,
    role,
    full_name,
    created_at,
    updated_at
  FROM profiles
) TO '/tmp/profiles_export.csv' WITH CSV HEADER;
```

### Paso 2: Importar a MySQL

```sql
-- MySQL
LOAD DATA LOCAL INFILE '/tmp/profiles_export.csv'
INTO TABLE users
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(id, email, @dummy, full_name, created_at, updated_at)
SET
  password_hash = '$2b$10$defaulthashformigratedusers',
  role = 'worker',
  active = TRUE;
```

**⚠️ IMPORTANTE:** Los usuarios migrados necesitarán restablecer su contraseña ya que Supabase gestiona las contraseñas internamente.

### Paso 3: Script de Migración Python

```python
import mysql.connector
from supabase import create_client
import bcrypt

# Configuración
supabase = create_client(SUPABASE_URL, SUPABASE_KEY)
mysql_conn = mysql.connector.connect(
    host='localhost',
    user='root',
    password='password',
    database='amo'
)

# Obtener usuarios de Supabase
profiles = supabase.table('profiles').select('*').execute()

# Insertar en MySQL
cursor = mysql_conn.cursor()
default_password = bcrypt.hashpw('temporal123'.encode(), bcrypt.gensalt())

for profile in profiles.data:
    cursor.execute("""
        INSERT INTO users (id, email, password_hash, role, full_name, created_at)
        VALUES (%s, %s, %s, %s, %s, %s)
    """, (
        profile['id'],
        profile['email'],
        default_password,
        profile['role'],
        profile['full_name'],
        profile['created_at']
    ))

mysql_conn.commit()
print(f"Migrados {len(profiles.data)} usuarios")
```

---

## 🔐 Gestión de Autenticación

### Diferencias clave Supabase vs Custom Auth

| Aspecto | Supabase | MySQL Custom |
|---------|----------|--------------|
| Almacenamiento passwords | Auth interno | Bcrypt hash en `users.password_hash` |
| JWT tokens | Supabase Auth | PyJWT (Python) |
| Refresh tokens | Automático | Tabla `refresh_tokens` |
| Email verification | Integrado | Implementar custom |
| Password reset | Integrado | Implementar custom |
| RLS | PostgreSQL RLS | Lógica en backend |

### Implementación de Hashing de Passwords (Python)

```python
import bcrypt

# Crear hash
def hash_password(password: str) -> str:
    salt = bcrypt.gensalt()
    hashed = bcrypt.hashpw(password.encode('utf-8'), salt)
    return hashed.decode('utf-8')

# Verificar password
def verify_password(password: str, hashed: str) -> bool:
    return bcrypt.checkpw(
        password.encode('utf-8'),
        hashed.encode('utf-8')
    )
```

### Implementación de JWT (Python)

```python
import jwt
from datetime import datetime, timedelta

SECRET_KEY = "tu-secret-key-muy-seguro"  # ¡Usar variable de entorno!
ALGORITHM = "HS256"

def create_access_token(user_id: str, email: str, role: str) -> str:
    payload = {
        "sub": user_id,
        "email": email,
        "role": role,
        "iat": datetime.utcnow(),
        "exp": datetime.utcnow() + timedelta(hours=1)
    }
    return jwt.encode(payload, SECRET_KEY, algorithm=ALGORITHM)

def verify_token(token: str) -> dict:
    try:
        payload = jwt.decode(token, SECRET_KEY, algorithms=[ALGORITHM])
        return payload
    except jwt.ExpiredSignatureError:
        raise Exception("Token expirado")
    except jwt.InvalidTokenError:
        raise Exception("Token inválido")
```

---

## 🔄 Triggers y Funciones

### Trigger: Actualizar contador de citas del cliente

```sql
DELIMITER $$

CREATE TRIGGER after_appointment_completed
AFTER UPDATE ON appointments
FOR EACH ROW
BEGIN
  IF NEW.status = 'completed' AND OLD.status != 'completed' THEN
    UPDATE clients
    SET
      total_appointments = total_appointments + 1,
      total_spent = total_spent + COALESCE(NEW.actual_price,
                    (SELECT price FROM services WHERE id = NEW.service_id))
    WHERE id = NEW.client_id;
  END IF;
END$$

DELIMITER ;
```

### Trigger: Validar horarios de cita

```sql
DELIMITER $$

CREATE TRIGGER before_appointment_insert
BEFORE INSERT ON appointments
FOR EACH ROW
BEGIN
  DECLARE overlap_count INT;

  -- Verificar conflictos de horario para el trabajador
  SELECT COUNT(*) INTO overlap_count
  FROM appointments
  WHERE worker_id = NEW.worker_id
    AND date = NEW.date
    AND status NOT IN ('cancelled', 'no_show')
    AND (
      (NEW.start_time >= start_time AND NEW.start_time < end_time)
      OR (NEW.end_time > start_time AND NEW.end_time <= end_time)
      OR (NEW.start_time <= start_time AND NEW.end_time >= end_time)
    );

  IF overlap_count > 0 THEN
    SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT = 'El trabajador ya tiene una cita en ese horario';
  END IF;
END$$

DELIMITER ;
```

### Trigger: Calcular end_time automáticamente

```sql
DELIMITER $$

CREATE TRIGGER before_appointment_insert_calculate_end
BEFORE INSERT ON appointments
FOR EACH ROW
BEGIN
  DECLARE service_duration INT;

  SELECT duration_minutes INTO service_duration
  FROM services
  WHERE id = NEW.service_id;

  SET NEW.end_time = ADDTIME(NEW.start_time,
                             SEC_TO_TIME(service_duration * 60));
END$$

DELIMITER ;
```

---

## 📊 Índices para Performance

### Índices recomendados adicionales

```sql
-- Consultas de disponibilidad del trabajador
CREATE INDEX idx_appointments_worker_date_status
ON appointments(worker_id, date, status);

-- Búsqueda de clientes por cualquier campo
CREATE FULLTEXT INDEX idx_clients_search
ON clients(name, email, phone);

-- Histórico de citas de un cliente
CREATE INDEX idx_appointments_client_date
ON appointments(client_id, date DESC);

-- Limpieza de tokens expirados
CREATE INDEX idx_refresh_tokens_expires
ON refresh_tokens(expires_at);
```

---

## 🚀 Script Completo de Inicialización

```sql
-- Crear base de datos
CREATE DATABASE IF NOT EXISTS amo
CHARACTER SET utf8mb4
COLLATE utf8mb4_unicode_ci;

USE amo;

-- 1. Tabla users
CREATE TABLE users (
  -- (ver definición completa arriba)
);

-- 2. Tabla clients
CREATE TABLE clients (
  -- (ver definición completa arriba)
);

-- 3. Tabla services
CREATE TABLE services (
  -- (ver definición completa arriba)
);

-- 4. Tabla appointments
CREATE TABLE appointments (
  -- (ver definición completa arriba)
);

-- 5. Tabla business_settings
CREATE TABLE business_settings (
  -- (ver definición completa arriba)
);

-- 6. Tabla refresh_tokens
CREATE TABLE refresh_tokens (
  -- (ver definición completa arriba)
);

-- 7. Tabla token_blacklist
CREATE TABLE token_blacklist (
  -- (ver definición completa arriba)
);

-- Insertar configuración inicial
INSERT INTO business_settings (business_name, timezone, currency)
VALUES ('AMO - Gestión de Citas', 'Europe/Madrid', 'EUR');

-- Crear usuario admin inicial
INSERT INTO users (email, password_hash, role, full_name, active)
VALUES (
  'admin@amo.com',
  '$2b$10$...',  -- Hash de 'password123'
  'admin',
  'Administrador Principal',
  TRUE
);
```

---

## ⚠️ Consideraciones de Seguridad

1. **Passwords:**
   - NUNCA almacenar en texto plano
   - Usar bcrypt con al menos 10 rounds
   - Implementar política de contraseñas fuertes

2. **JWT Secret:**
   - Generar secret key criptográficamente seguro
   - Almacenar en variable de entorno
   - Rotar periódicamente

3. **SQL Injection:**
   - SIEMPRE usar prepared statements
   - NUNCA concatenar strings en queries
   - Validar todos los inputs

4. **Permisos MySQL:**
   - Usuario de aplicación con permisos mínimos necesarios
   - No usar root en producción
   - Habilitar SSL para conexiones

---

## 🔄 Estrategia de Migración Recomendada

### Opción 1: Migración Directa (Downtime)
1. Poner aplicación en mantenimiento
2. Exportar datos de Supabase
3. Crear esquema en MySQL
4. Importar datos
5. Actualizar frontend para usar nueva API
6. Reactivar aplicación

**Ventajas:** Simple, garantiza consistencia
**Desventajas:** Requiere downtime

### Opción 2: Migración Gradual (Sin downtime)
1. Desplegar backend Python + MySQL
2. Implementar doble escritura (Supabase + MySQL)
3. Migrar datos históricos
4. Cambiar lecturas a MySQL progresivamente
5. Eliminar escrituras a Supabase
6. Desactivar Supabase

**Ventajas:** Sin downtime
**Desventajas:** Más complejo, requiere sincronización

### Recomendación
Para un proyecto nuevo como AMO, **Opción 1** es suficiente. El downtime será mínimo (< 1 hora).

---

## 📝 Checklist de Migración

- [ ] Instalar MySQL 8+ en VPS Hostinger
- [ ] Crear base de datos `amo`
- [ ] Ejecutar script de inicialización completo
- [ ] Crear usuario MySQL para aplicación
- [ ] Configurar variables de entorno en backend Python
- [ ] Implementar funciones de auth (hash, JWT)
- [ ] Migrar datos de usuarios existentes
- [ ] Probar endpoints de autenticación
- [ ] Actualizar frontend para usar nueva API
- [ ] Configurar backup automático de MySQL
- [ ] Configurar monitoring y logs
- [ ] Documentar credenciales en gestor seguro

---

## 🛠️ Herramientas Recomendadas

- **MySQL Workbench**: Diseño y gestión de esquema
- **DBeaver**: Cliente multiplataforma
- **mysqldump**: Backups automáticos
- **pt-online-schema-change**: Cambios de esquema sin downtime
- **Alembic** (Python): Migraciones versionadas

---

**Documento vivo:** Se actualizará con el esquema final completo cuando se implementen todas las funcionalidades.
