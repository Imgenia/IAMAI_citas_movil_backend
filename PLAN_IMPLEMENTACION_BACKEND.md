# 🚀 PLAN DE IMPLEMENTACIÓN BACKEND - PLATAFORMA AMO

**Versión:** 1.0.0  
**Fecha:** 28 de Noviembre de 2025  
**Estado:** Inicio de implementación

---

## 📊 CONFIGURACIÓN DE INFRAESTRUCTURA

### Base de Datos MySQL (Hostinger VPS)
```
IP:       31.97.199.217
Puerto:   3310
Database: citas_movil
Usuario:  imgenia
Password: [CONFIGURAR EN .env]

URL Completa:
mysql://imgenia:PASSWORD@31.97.199.217:3310/citas_movil
```

**⚠️ IMPORTANTE:** La base de datos ya está en el VPS de Hostinger, NO es local.

---

## 🎯 OBJETIVO PRINCIPAL

Crear un **backend Python con FastAPI** que:
1. Se conecte a la base de datos MySQL remota en Hostinger
2. Replique toda la funcionalidad actual de Supabase
3. Mantenga las mismas estructuras de datos
4. Implemente autenticación JWT custom
5. Proporcione todos los endpoints documentados en `documentacion/02_API_ENDPOINTS.md`

---

## 📁 ESTRUCTURA DEL PROYECTO BACKEND

```
project/
├── backend/                          # ← NUEVO DIRECTORIO PRINCIPAL
│   ├── app/
│   │   ├── __init__.py
│   │   ├── main.py                  # FastAPI app principal
│   │   ├── config.py                # Configuración desde .env
│   │   ├── database.py              # Conexión a MySQL Hostinger
│   │   │
│   │   ├── models/                  # SQLAlchemy models (ORM)
│   │   │   ├── __init__.py
│   │   │   ├── user.py              # Modelo usuarios
│   │   │   ├── worker.py            # Modelo trabajadores
│   │   │   ├── service.py           # Modelo servicios
│   │   │   ├── client.py            # Modelo clientes
│   │   │   ├── appointment.py       # Modelo citas
│   │   │   ├── conversation.py      # Modelo conversaciones
│   │   │   ├── message.py           # Modelo mensajes
│   │   │   └── business_settings.py # Modelo configuración
│   │   │
│   │   ├── schemas/                 # Pydantic schemas (validación)
│   │   │   ├── __init__.py
│   │   │   ├── auth.py              # Schemas de autenticación
│   │   │   ├── user.py              # Schemas de usuarios
│   │   │   ├── worker.py            # Schemas de trabajadores
│   │   │   ├── service.py           # Schemas de servicios
│   │   │   ├── client.py            # Schemas de clientes
│   │   │   ├── appointment.py       # Schemas de citas
│   │   │   └── stats.py             # Schemas de estadísticas
│   │   │
│   │   ├── routers/                 # Endpoints REST
│   │   │   ├── __init__.py
│   │   │   ├── auth.py              # POST /auth/login, /refresh
│   │   │   ├── users.py             # GET /users/me
│   │   │   ├── workers.py           # CRUD trabajadores
│   │   │   ├── services.py          # CRUD servicios
│   │   │   ├── clients.py           # CRUD clientes
│   │   │   ├── appointments.py      # CRUD citas
│   │   │   └── stats.py             # Estadísticas y ocupación
│   │   │
│   │   ├── services/                # Lógica de negocio
│   │   │   ├── __init__.py
│   │   │   ├── auth_service.py      # Lógica de autenticación
│   │   │   ├── appointment_service.py # Lógica de citas
│   │   │   └── stats_service.py     # Lógica de estadísticas
│   │   │
│   │   ├── utils/                   # Utilidades
│   │   │   ├── __init__.py
│   │   │   ├── security.py          # JWT, bcrypt
│   │   │   ├── dependencies.py      # Inyección de dependencias
│   │   │   └── validators.py        # Validaciones custom
│   │   │
│   │   └── middleware/              # Middleware
│   │       ├── __init__.py
│   │       ├── cors.py              # CORS headers
│   │       └── logging.py           # Request logging
│   │
│   ├── scripts/                     # Scripts útiles
│   │   ├── migrate_from_supabase.py # Migrar datos desde Supabase
│   │   ├── create_tables.py         # Crear esquema en MySQL
│   │   └── seed_initial_data.py     # Datos iniciales
│   │
│   ├── tests/                       # Tests (pytest)
│   │   ├── __init__.py
│   │   ├── test_auth.py
│   │   ├── test_appointments.py
│   │   └── test_stats.py
│   │
│   ├── requirements.txt             # Dependencias Python
│   ├── .env                         # Variables de entorno (NO SUBIR A GIT)
│   ├── .env.example                 # Ejemplo de .env
│   ├── .gitignore                   # Git ignore
│   └── README.md                    # Documentación del backend
│
├── documentacion/                   # ← CONSERVAR (guías técnicas)
├── .cursor/                         # ← CONSERVAR (reglas del proyecto)
│
└── [archivos del frontend]          # ← NO TOCAR por ahora
```

---

## 📝 PLAN DE IMPLEMENTACIÓN PASO A PASO

---

## ✅ FASE 0: PREPARACIÓN (30 minutos)

### Paso 0.1: Verificar Acceso a Base de Datos

**Probar conexión con MySQL Workbench o CLI:**
```bash
mysql -h 31.97.199.217 -P 3310 -u imgenia -p citas_movil
```

**Verificar tablas existentes:**
```sql
SHOW TABLES;
```

Si no hay tablas, necesitaremos crearlas en Fase 1.

### Paso 0.2: Backup de Datos de Supabase

**Exportar datos actuales desde Supabase:**
```bash
# Conectar a Supabase y exportar
# (Usaremos script Python en Fase 2)
```

---

## ✅ FASE 1: SETUP INICIAL DEL BACKEND (2 horas)

### Paso 1.1: Crear Estructura de Carpetas

```bash
# Desde la raíz del proyecto
mkdir -p backend/app/{models,schemas,routers,services,utils,middleware}
mkdir -p backend/scripts
mkdir -p backend/tests
```

### Paso 1.2: Crear Archivo de Dependencias

**backend/requirements.txt:**
```txt
# FastAPI y servidor
fastapi==0.109.0
uvicorn[standard]==0.27.0

# Base de datos
sqlalchemy==2.0.25
pymysql==1.1.0
aiomysql==0.2.0
cryptography==41.0.7

# Validación y configuración
pydantic==2.5.3
pydantic-settings==2.1.0
python-dotenv==1.0.0

# Autenticación y seguridad
python-jose[cryptography]==3.3.0
passlib[bcrypt]==1.7.4
python-multipart==0.0.6

# CORS
python-cors==1.0.0

# Testing
pytest==7.4.3
pytest-asyncio==0.21.1
httpx==0.26.0
```

### Paso 1.3: Instalar Dependencias

```bash
cd backend
python -m venv venv

# Windows
venv\Scripts\activate

# Linux/Mac
source venv/bin/activate

pip install -r requirements.txt
```

### Paso 1.4: Crear Archivo .env

**backend/.env:**
```env
# Base de Datos MySQL Hostinger
DATABASE_HOST=31.97.199.217
DATABASE_PORT=3310
DATABASE_NAME=citas_movil
DATABASE_USER=imgenia
DATABASE_PASSWORD=TU_PASSWORD_AQUI

# Construir URL completa
DATABASE_URL=mysql+pymysql://imgenia:TU_PASSWORD_AQUI@31.97.199.217:3310/citas_movil

# JWT Configuration
JWT_SECRET_KEY=CAMBIAR_POR_KEY_SEGURA_MINIMO_32_CARACTERES
JWT_ALGORITHM=HS256
JWT_EXPIRE_MINUTES=60

# CORS Origins (separados por comas)
CORS_ORIGINS=http://localhost:5173,https://amo.tu-dominio.com

# Environment
ENVIRONMENT=development
DEBUG=True

# Logging
LOG_LEVEL=INFO
```

**Generar JWT_SECRET_KEY:**
```bash
python -c "import secrets; print(secrets.token_urlsafe(32))"
```

### Paso 1.5: Crear .env.example (para Git)

**backend/.env.example:**
```env
# Base de Datos MySQL Hostinger
DATABASE_HOST=31.97.199.217
DATABASE_PORT=3310
DATABASE_NAME=citas_movil
DATABASE_USER=imgenia
DATABASE_PASSWORD=YOUR_PASSWORD_HERE

# JWT Configuration
JWT_SECRET_KEY=GENERATE_WITH_PYTHON_SECRETS
JWT_ALGORITHM=HS256
JWT_EXPIRE_MINUTES=60

# CORS Origins
CORS_ORIGINS=http://localhost:5173,https://amo.tu-dominio.com

# Environment
ENVIRONMENT=development
DEBUG=True
```

### Paso 1.6: Crear .gitignore

**backend/.gitignore:**
```
# Python
__pycache__/
*.py[cod]
*$py.class
*.so
.Python
venv/
env/
ENV/

# Environment variables
.env

# IDE
.vscode/
.idea/
*.swp
*.swo

# Testing
.pytest_cache/
.coverage
htmlcov/

# Logs
*.log
```

### Paso 1.7: Crear Configuración

**backend/app/config.py:**
```python
from pydantic_settings import BaseSettings
from typing import List

class Settings(BaseSettings):
    # Database
    DATABASE_HOST: str
    DATABASE_PORT: int
    DATABASE_NAME: str
    DATABASE_USER: str
    DATABASE_PASSWORD: str
    
    @property
    def DATABASE_URL(self) -> str:
        return f"mysql+pymysql://{self.DATABASE_USER}:{self.DATABASE_PASSWORD}@{self.DATABASE_HOST}:{self.DATABASE_PORT}/{self.DATABASE_NAME}"
    
    # JWT
    JWT_SECRET_KEY: str
    JWT_ALGORITHM: str = "HS256"
    JWT_EXPIRE_MINUTES: int = 60
    
    # CORS
    CORS_ORIGINS: str = "http://localhost:5173"
    
    @property
    def CORS_ORIGINS_LIST(self) -> List[str]:
        return [origin.strip() for origin in self.CORS_ORIGINS.split(",")]
    
    # Environment
    ENVIRONMENT: str = "development"
    DEBUG: bool = True
    
    class Config:
        env_file = ".env"
        case_sensitive = True

settings = Settings()
```

### Paso 1.8: Crear Conexión a Base de Datos

**backend/app/database.py:**
```python
from sqlalchemy import create_engine
from sqlalchemy.ext.declarative import declarative_base
from sqlalchemy.orm import sessionmaker
from app.config import settings

# Crear engine de SQLAlchemy
engine = create_engine(
    settings.DATABASE_URL,
    pool_pre_ping=True,  # Verificar conexión antes de usar
    pool_recycle=3600,   # Reciclar conexiones cada hora
    echo=settings.DEBUG  # Log SQL queries en desarrollo
)

# Session maker
SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)

# Base para modelos
Base = declarative_base()

# Dependency para obtener DB session
def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()
```

---

## ✅ FASE 2: ESQUEMA DE BASE DE DATOS (3 horas)

### Paso 2.1: Verificar Estado Actual de la BD

**backend/scripts/check_database.py:**
```python
import pymysql
from app.config import settings

def check_database():
    try:
        connection = pymysql.connect(
            host=settings.DATABASE_HOST,
            port=settings.DATABASE_PORT,
            user=settings.DATABASE_USER,
            password=settings.DATABASE_PASSWORD,
            database=settings.DATABASE_NAME
        )
        
        cursor = connection.cursor()
        
        # Ver tablas existentes
        cursor.execute("SHOW TABLES")
        tables = cursor.fetchall()
        
        print(f"✅ Conexión exitosa a {settings.DATABASE_NAME}")
        print(f"\nTablas existentes ({len(tables)}):")
        for table in tables:
            print(f"  - {table[0]}")
        
        cursor.close()
        connection.close()
        
    except Exception as e:
        print(f"❌ Error de conexión: {e}")

if __name__ == "__main__":
    check_database()
```

**Ejecutar:**
```bash
cd backend
python scripts/check_database.py
```

### Paso 2.2: Crear Script de Esquema Completo

**backend/scripts/create_schema.sql:**
```sql
-- ============================================================================
-- ESQUEMA COMPLETO DE BASE DE DATOS - PLATAFORMA AMO
-- Basado en: documentacion/03_MIGRACION_BASE_DATOS.md
-- ============================================================================

USE citas_movil;

-- Limpiar tablas existentes (CUIDADO: Borra datos)
-- SET FOREIGN_KEY_CHECKS = 0;
-- DROP TABLE IF EXISTS messages, conversations, appointments, clients, workers, services, refresh_tokens, users, business_settings;
-- SET FOREIGN_KEY_CHECKS = 1;

-- ============================================================================
-- 1. TABLA: users (Reemplaza profiles de Supabase)
-- ============================================================================

CREATE TABLE IF NOT EXISTS users (
  id CHAR(36) PRIMARY KEY,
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

-- ============================================================================
-- 2. TABLA: services (Catálogo de servicios)
-- ============================================================================

CREATE TABLE IF NOT EXISTS services (
  id CHAR(36) PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  description TEXT,
  duration INT NOT NULL CHECK (duration > 0),
  price DECIMAL(10, 2) NOT NULL CHECK (price >= 0),
  category VARCHAR(100),
  active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  
  INDEX idx_name (name),
  INDEX idx_active (active),
  INDEX idx_category (category)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- 3. TABLA: workers (Personal del negocio)
-- ============================================================================

CREATE TABLE IF NOT EXISTS workers (
  id CHAR(36) PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  email VARCHAR(255) UNIQUE NOT NULL,
  phone VARCHAR(20),
  role ENUM('admin', 'worker') NOT NULL,
  service_ids JSON,
  schedule JSON,
  active BOOLEAN NOT NULL DEFAULT TRUE,
  hire_date DATE,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  
  FOREIGN KEY (id) REFERENCES users(id) ON DELETE CASCADE,
  INDEX idx_email (email),
  INDEX idx_active (active),
  INDEX idx_role (role)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- 4. TABLA: clients (Base de clientes)
-- ============================================================================

CREATE TABLE IF NOT EXISTS clients (
  id CHAR(36) PRIMARY KEY,
  user_id CHAR(36),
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

-- ============================================================================
-- 5. TABLA: appointments (Citas y reservas)
-- ============================================================================

CREATE TABLE IF NOT EXISTS appointments (
  id CHAR(36) PRIMARY KEY,
  worker_id CHAR(36) NOT NULL,
  client_id CHAR(36) NOT NULL,
  service_id CHAR(36) NOT NULL,
  appointment_date DATE NOT NULL,
  start_time TIME NOT NULL,
  end_time TIME NOT NULL,
  status ENUM('pending', 'confirmed', 'in-progress', 'completed', 'cancelled', 'no-show') NOT NULL DEFAULT 'pending',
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

-- ============================================================================
-- 6. TABLA: conversations (Conversaciones con clientes)
-- ============================================================================

CREATE TABLE IF NOT EXISTS conversations (
  id CHAR(36) PRIMARY KEY,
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

-- ============================================================================
-- 7. TABLA: messages (Mensajes de conversaciones)
-- ============================================================================

CREATE TABLE IF NOT EXISTS messages (
  id CHAR(36) PRIMARY KEY,
  conversation_id CHAR(36) NOT NULL,
  sender_type ENUM('client', 'iamai') NOT NULL,
  content TEXT NOT NULL,
  sentiment ENUM('positive', 'neutral', 'negative') DEFAULT 'neutral',
  intent VARCHAR(100),
  metadata JSON,
  sent_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  
  FOREIGN KEY (conversation_id) REFERENCES conversations(id) ON DELETE CASCADE,
  INDEX idx_conversation_id (conversation_id),
  INDEX idx_sent_at (sent_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- 8. TABLA: business_settings (Configuración del negocio)
-- ============================================================================

CREATE TABLE IF NOT EXISTS business_settings (
  id CHAR(36) PRIMARY KEY,
  business_name VARCHAR(255) DEFAULT 'Mi Negocio',
  email VARCHAR(255),
  phone VARCHAR(20),
  website VARCHAR(255),
  address TEXT,
  description TEXT,
  schedule JSON,
  cancellation_hours INT DEFAULT 24,
  cancellation_unit ENUM('minutes', 'hours', 'days') DEFAULT 'hours',
  appointment_flow ENUM('automatic', 'manual') DEFAULT 'automatic',
  notifications JSON,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- 9. TABLA: refresh_tokens (Tokens de renovación)
-- ============================================================================

CREATE TABLE IF NOT EXISTS refresh_tokens (
  id CHAR(36) PRIMARY KEY,
  user_id CHAR(36) NOT NULL,
  token VARCHAR(512) NOT NULL UNIQUE,
  expires_at DATETIME NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  INDEX idx_user_id (user_id),
  INDEX idx_token (token),
  INDEX idx_expires_at (expires_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- DATOS INICIALES
-- ============================================================================

-- Insertar configuración inicial del negocio
INSERT INTO business_settings (id, business_name) 
VALUES (UUID(), 'AMO - Gestión de Citas')
ON DUPLICATE KEY UPDATE business_name = business_name;

-- ============================================================================
-- FIN DEL ESQUEMA
-- ============================================================================
```

### Paso 2.3: Ejecutar Script de Esquema

```bash
# Opción 1: Desde MySQL CLI
mysql -h 31.97.199.217 -P 3310 -u imgenia -p citas_movil < scripts/create_schema.sql

# Opción 2: Desde Python
python scripts/create_tables.py
```

**backend/scripts/create_tables.py:**
```python
import pymysql
from app.config import settings

def create_tables():
    try:
        connection = pymysql.connect(
            host=settings.DATABASE_HOST,
            port=settings.DATABASE_PORT,
            user=settings.DATABASE_USER,
            password=settings.DATABASE_PASSWORD,
            database=settings.DATABASE_NAME
        )
        
        cursor = connection.cursor()
        
        # Leer script SQL
        with open('scripts/create_schema.sql', 'r', encoding='utf-8') as f:
            sql_script = f.read()
        
        # Ejecutar cada statement
        for statement in sql_script.split(';'):
            if statement.strip():
                cursor.execute(statement)
        
        connection.commit()
        print("✅ Esquema creado exitosamente")
        
        # Verificar tablas creadas
        cursor.execute("SHOW TABLES")
        tables = cursor.fetchall()
        print(f"\nTablas creadas ({len(tables)}):")
        for table in tables:
            print(f"  - {table[0]}")
        
        cursor.close()
        connection.close()
        
    except Exception as e:
        print(f"❌ Error: {e}")

if __name__ == "__main__":
    create_tables()
```

---

## ✅ FASE 3: MIGRACIÓN DE DATOS DESDE SUPABASE (2 horas)

### Paso 3.1: Script de Migración

**backend/scripts/migrate_from_supabase.py:**
```python
import os
import json
import uuid
from datetime import datetime
import pymysql
from supabase import create_client
from passlib.context import CryptContext
from dotenv import load_dotenv

load_dotenv()

# Inicializar bcrypt para passwords
pwd_context = CryptContext(schemes=["bcrypt"], deprecated="auto")

# Conectar a Supabase
supabase = create_client(
    os.getenv('SUPABASE_URL'),
    os.getenv('SUPABASE_KEY')
)

# Conectar a MySQL
mysql_conn = pymysql.connect(
    host=os.getenv('DATABASE_HOST'),
    port=int(os.getenv('DATABASE_PORT')),
    user=os.getenv('DATABASE_USER'),
    password=os.getenv('DATABASE_PASSWORD'),
    database=os.getenv('DATABASE_NAME')
)

cursor = mysql_conn.cursor()

def migrate_users():
    """Migrar usuarios desde Supabase profiles a MySQL users"""
    print("\n📊 Migrando usuarios...")
    
    profiles = supabase.table('profiles').select('*').execute()
    
    # Password por defecto para usuarios migrados (deben cambiarla)
    default_password = pwd_context.hash('temporal123')
    
    for profile in profiles.data:
        cursor.execute("""
            INSERT INTO users (id, email, password_hash, role, full_name, 
                             active, created_at)
            VALUES (%s, %s, %s, %s, %s, TRUE, %s)
            ON DUPLICATE KEY UPDATE email = email
        """, (
            profile['id'],
            profile['email'],
            default_password,
            profile['role'],
            profile.get('full_name'),
            profile.get('created_at', datetime.now())
        ))
    
    mysql_conn.commit()
    print(f"  ✅ {len(profiles.data)} usuarios migrados")

def migrate_services():
    """Migrar servicios"""
    print("\n💇 Migrando servicios...")
    
    services = supabase.table('services').select('*').execute()
    
    for service in services.data:
        cursor.execute("""
            INSERT INTO services (id, name, description, duration, price, 
                                category, active, created_at)
            VALUES (%s, %s, %s, %s, %s, %s, %s, %s)
            ON DUPLICATE KEY UPDATE name = name
        """, (
            service['id'],
            service['name'],
            service.get('description'),
            service['duration'],
            service['price'],
            service['category'],
            service.get('active', True),
            service.get('created_at', datetime.now())
        ))
    
    mysql_conn.commit()
    print(f"  ✅ {len(services.data)} servicios migrados")

def migrate_workers():
    """Migrar trabajadores"""
    print("\n👷 Migrando trabajadores...")
    
    workers = supabase.table('workers').select('*').execute()
    
    for worker in workers.data:
        # Convertir service_ids y schedule a JSON
        service_ids_json = json.dumps(worker.get('service_ids', []))
        schedule_json = json.dumps(worker.get('schedule', {}))
        
        cursor.execute("""
            INSERT INTO workers (id, name, email, phone, role, service_ids, 
                               schedule, active, hire_date, created_at)
            VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
            ON DUPLICATE KEY UPDATE name = name
        """, (
            worker['id'],
            worker['name'],
            worker['email'],
            worker.get('phone'),
            worker['role'],
            service_ids_json,
            schedule_json,
            worker.get('active', True),
            worker.get('hire_date'),
            worker.get('created_at', datetime.now())
        ))
    
    mysql_conn.commit()
    print(f"  ✅ {len(workers.data)} trabajadores migrados")

def migrate_clients():
    """Migrar clientes"""
    print("\n👤 Migrando clientes...")
    
    clients = supabase.table('clients').select('*').execute()
    
    for client in clients.data:
        cursor.execute("""
            INSERT INTO clients (id, name, email, phone, address, 
                               telegram_username, telegram_id, client_type,
                               preferred_worker_id, preferred_channel, notes,
                               total_appointments, completed_appointments,
                               total_revenue, last_visit_date, active, created_at)
            VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
            ON DUPLICATE KEY UPDATE name = name
        """, (
            client['id'],
            client['name'],
            client.get('email'),
            client.get('phone'),
            client.get('address'),
            client.get('telegram_username'),
            client.get('telegram_id'),
            client.get('client_type', 'nuevo'),
            client.get('preferred_worker_id'),
            client.get('preferred_channel', 'whatsapp'),
            client.get('notes'),
            client.get('total_appointments', 0),
            client.get('completed_appointments', 0),
            client.get('total_revenue', 0.00),
            client.get('last_visit_date'),
            client.get('active', True),
            client.get('created_at', datetime.now())
        ))
    
    mysql_conn.commit()
    print(f"  ✅ {len(clients.data)} clientes migrados")

def migrate_appointments():
    """Migrar citas"""
    print("\n📅 Migrando citas...")
    
    appointments = supabase.table('appointments').select('*').execute()
    
    for apt in appointments.data:
        cursor.execute("""
            INSERT INTO appointments (id, worker_id, client_id, service_id,
                                    appointment_date, start_time, end_time,
                                    status, assignment_mode, channel,
                                    internal_notes, cancellation_reason,
                                    cancelled_at, created_at)
            VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
            ON DUPLICATE KEY UPDATE status = status
        """, (
            apt['id'],
            apt['worker_id'],
            apt['client_id'],
            apt['service_id'],
            apt['appointment_date'],
            apt['start_time'],
            apt['end_time'],
            apt['status'],
            apt.get('assignment_mode', 'automatic'),
            apt.get('channel'),
            apt.get('internal_notes'),
            apt.get('cancellation_reason'),
            apt.get('cancelled_at'),
            apt.get('created_at', datetime.now())
        ))
    
    mysql_conn.commit()
    print(f"  ✅ {len(appointments.data)} citas migradas")

def migrate_all():
    """Migrar todos los datos"""
    print("🚀 Iniciando migración desde Supabase a MySQL...")
    print(f"Destino: {os.getenv('DATABASE_NAME')} @ {os.getenv('DATABASE_HOST')}")
    
    try:
        migrate_users()
        migrate_services()
        migrate_workers()
        migrate_clients()
        migrate_appointments()
        
        print("\n✅ ¡Migración completada exitosamente!")
        
        # Mostrar resumen
        cursor.execute("SELECT COUNT(*) FROM users")
        print(f"\n📊 Resumen:")
        print(f"  - Usuarios: {cursor.fetchone()[0]}")
        
        cursor.execute("SELECT COUNT(*) FROM services")
        print(f"  - Servicios: {cursor.fetchone()[0]}")
        
        cursor.execute("SELECT COUNT(*) FROM workers")
        print(f"  - Trabajadores: {cursor.fetchone()[0]}")
        
        cursor.execute("SELECT COUNT(*) FROM clients")
        print(f"  - Clientes: {cursor.fetchone()[0]}")
        
        cursor.execute("SELECT COUNT(*) FROM appointments")
        print(f"  - Citas: {cursor.fetchone()[0]}")
        
    except Exception as e:
        print(f"\n❌ Error durante la migración: {e}")
        mysql_conn.rollback()
    finally:
        cursor.close()
        mysql_conn.close()

if __name__ == "__main__":
    migrate_all()
```

**Ejecutar migración:**
```bash
cd backend
python scripts/migrate_from_supabase.py
```

---

## ✅ FASE 4: MODELOS SQLAlchemy (2 horas)

### Paso 4.1: Modelo Base

**backend/app/models/__init__.py:**
```python
from app.database import Base
from app.models.user import User
from app.models.worker import Worker
from app.models.service import Service
from app.models.client import Client
from app.models.appointment import Appointment
from app.models.conversation import Conversation
from app.models.message import Message
from app.models.business_settings import BusinessSettings

__all__ = [
    'Base',
    'User',
    'Worker',
    'Service',
    'Client',
    'Appointment',
    'Conversation',
    'Message',
    'BusinessSettings'
]
```

### Paso 4.2: Modelo User

**backend/app/models/user.py:**
```python
from sqlalchemy import Column, String, Boolean, DateTime, Enum
from sqlalchemy.sql import func
from app.database import Base
import enum

class UserRole(str, enum.Enum):
    ADMIN = "admin"
    WORKER = "worker"
    CLIENT = "client"

class User(Base):
    __tablename__ = "users"
    
    id = Column(String(36), primary_key=True)
    email = Column(String(255), unique=True, nullable=False, index=True)
    password_hash = Column(String(255), nullable=False)
    role = Column(Enum(UserRole), nullable=False, default=UserRole.CLIENT)
    full_name = Column(String(255))
    phone = Column(String(20))
    avatar_url = Column(String(512))
    active = Column(Boolean, default=True, nullable=False)
    email_verified = Column(Boolean, default=False, nullable=False)
    last_login_at = Column(DateTime)
    created_at = Column(DateTime, nullable=False, server_default=func.now())
    updated_at = Column(DateTime, nullable=False, server_default=func.now(), onupdate=func.now())
```

### Paso 4.3: Modelo Service

**backend/app/models/service.py:**
```python
from sqlalchemy import Column, String, Integer, Numeric, Boolean, DateTime, Text
from sqlalchemy.sql import func
from app.database import Base

class Service(Base):
    __tablename__ = "services"
    
    id = Column(String(36), primary_key=True)
    name = Column(String(255), nullable=False)
    description = Column(Text)
    duration = Column(Integer, nullable=False)  # minutos
    price = Column(Numeric(10, 2), nullable=False)
    category = Column(String(100))
    active = Column(Boolean, default=True, nullable=False)
    created_at = Column(DateTime, nullable=False, server_default=func.now())
    updated_at = Column(DateTime, nullable=False, server_default=func.now(), onupdate=func.now())
```

### Paso 4.4: Modelo Worker

**backend/app/models/worker.py:**
```python
from sqlalchemy import Column, String, Date, Boolean, DateTime, Enum, JSON, ForeignKey
from sqlalchemy.sql import func
from app.database import Base
import enum

class WorkerRole(str, enum.Enum):
    ADMIN = "admin"
    WORKER = "worker"

class Worker(Base):
    __tablename__ = "workers"
    
    id = Column(String(36), ForeignKey('users.id', ondelete='CASCADE'), primary_key=True)
    name = Column(String(255), nullable=False)
    email = Column(String(255), unique=True, nullable=False)
    phone = Column(String(20))
    role = Column(Enum(WorkerRole), nullable=False)
    service_ids = Column(JSON)  # Array de UUIDs
    schedule = Column(JSON)  # Horario semanal
    active = Column(Boolean, default=True, nullable=False)
    hire_date = Column(Date)
    created_at = Column(DateTime, nullable=False, server_default=func.now())
    updated_at = Column(DateTime, nullable=False, server_default=func.now(), onupdate=func.now())
```

### Paso 4.5: Resto de Modelos

(Similares, siguiendo el esquema SQL. Los crearemos progresivamente)

---

## ✅ FASE 5: AUTENTICACIÓN JWT (3 horas)

### Paso 5.1: Utilidades de Seguridad

**backend/app/utils/security.py:**
```python
from datetime import datetime, timedelta
from typing import Optional
from jose import JWTError, jwt
from passlib.context import CryptContext
from app.config import settings

# Contexto de bcrypt
pwd_context = CryptContext(schemes=["bcrypt"], deprecated="auto")

def verify_password(plain_password: str, hashed_password: str) -> bool:
    """Verificar password contra hash"""
    return pwd_context.verify(plain_password, hashed_password)

def hash_password(password: str) -> str:
    """Hashear password con bcrypt"""
    return pwd_context.hash(password)

def create_access_token(data: dict, expires_delta: Optional[timedelta] = None) -> str:
    """Crear JWT access token"""
    to_encode = data.copy()
    
    if expires_delta:
        expire = datetime.utcnow() + expires_delta
    else:
        expire = datetime.utcnow() + timedelta(minutes=settings.JWT_EXPIRE_MINUTES)
    
    to_encode.update({
        "exp": expire,
        "iat": datetime.utcnow()
    })
    
    encoded_jwt = jwt.encode(
        to_encode,
        settings.JWT_SECRET_KEY,
        algorithm=settings.JWT_ALGORITHM
    )
    
    return encoded_jwt

def verify_token(token: str) -> Optional[dict]:
    """Verificar y decodificar JWT token"""
    try:
        payload = jwt.decode(
            token,
            settings.JWT_SECRET_KEY,
            algorithms=[settings.JWT_ALGORITHM]
        )
        return payload
    except JWTError:
        return None
```

### Paso 5.2: Dependencias de Autenticación

**backend/app/utils/dependencies.py:**
```python
from fastapi import Depends, HTTPException, status
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
from sqlalchemy.orm import Session
from app.database import get_db
from app.models.user import User
from app.utils.security import verify_token

security = HTTPBearer()

async def get_current_user(
    credentials: HTTPAuthorizationCredentials = Depends(security),
    db: Session = Depends(get_db)
) -> User:
    """Obtener usuario actual desde JWT token"""
    
    token = credentials.credentials
    payload = verify_token(token)
    
    if payload is None:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Token inválido o expirado"
        )
    
    user_id = payload.get("sub")
    if user_id is None:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Token inválido"
        )
    
    user = db.query(User).filter(User.id == user_id).first()
    if user is None or not user.active:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Usuario no encontrado o inactivo"
        )
    
    return user

async def get_current_admin_user(
    current_user: User = Depends(get_current_user)
) -> User:
    """Verificar que el usuario actual es admin"""
    if current_user.role != "admin":
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Solo administradores pueden realizar esta acción"
        )
    return current_user
```

### Paso 5.3: Schemas de Autenticación

**backend/app/schemas/auth.py:**
```python
from pydantic import BaseModel, EmailStr
from typing import Optional

class LoginRequest(BaseModel):
    email: EmailStr
    password: str

class TokenResponse(BaseModel):
    access_token: str
    token_type: str = "bearer"
    expires_in: int

class UserResponse(BaseModel):
    id: str
    email: str
    role: str
    full_name: Optional[str] = None
    
    class Config:
        from_attributes = True

class LoginResponse(BaseModel):
    access_token: str
    token_type: str = "bearer"
    expires_in: int
    user: UserResponse
```

### Paso 5.4: Router de Autenticación

**backend/app/routers/auth.py:**
```python
from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
from app.database import get_db
from app.models.user import User
from app.schemas.auth import LoginRequest, LoginResponse, UserResponse
from app.utils.security import verify_password, create_access_token
from app.config import settings

router = APIRouter(prefix="/auth", tags=["Autenticación"])

@router.post("/login", response_model=LoginResponse)
async def login(
    credentials: LoginRequest,
    db: Session = Depends(get_db)
):
    """
    Iniciar sesión con email y contraseña
    
    Devuelve JWT access token y datos del usuario
    """
    
    # Buscar usuario por email
    user = db.query(User).filter(User.email == credentials.email).first()
    
    # Verificar credenciales
    if not user or not verify_password(credentials.password, user.password_hash):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Credenciales inválidas"
        )
    
    # Verificar que usuario esté activo
    if not user.active:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Usuario inactivo"
        )
    
    # Crear access token
    access_token = create_access_token(
        data={
            "sub": str(user.id),
            "email": user.email,
            "role": user.role.value
        }
    )
    
    # Actualizar last_login
    from datetime import datetime
    user.last_login_at = datetime.utcnow()
    db.commit()
    
    return LoginResponse(
        access_token=access_token,
        token_type="bearer",
        expires_in=settings.JWT_EXPIRE_MINUTES * 60,
        user=UserResponse.from_orm(user)
    )
```

---

## ✅ FASE 6: APP PRINCIPAL (1 hora)

### Paso 6.1: Crear App Principal

**backend/app/main.py:**
```python
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from app.config import settings
from app.routers import auth
# Importar otros routers según se vayan creando

# Crear app FastAPI
app = FastAPI(
    title="AMO Backend API",
    description="Backend para Plataforma AMO - Gestión de Citas",
    version="1.0.0",
    docs_url="/docs",
    redoc_url="/redoc"
)

# Configurar CORS
app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.CORS_ORIGINS_LIST,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Incluir routers
app.include_router(auth.router, prefix="/api/v1")

# Health check
@app.get("/health")
async def health_check():
    return {"status": "healthy", "version": "1.0.0"}

# Root
@app.get("/")
async def root():
    return {
        "message": "AMO Backend API",
        "docs": "/docs",
        "health": "/health"
    }

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(
        "app.main:app",
        host="0.0.0.0",
        port=8000,
        reload=settings.DEBUG
    )
```

### Paso 6.2: Ejecutar Servidor

```bash
cd backend
python -m uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

**Probar:**
- http://localhost:8000 → Root
- http://localhost:8000/health → Health check
- http://localhost:8000/docs → Swagger UI (documentación interactiva)

---

## ✅ FASE 7: ENDPOINTS CRÍTICOS (Próximas fases)

### Endpoints por Implementar (en orden de prioridad):

1. **GET /api/v1/users/me** (Fase 7.1)
2. **GET /api/v1/services** (Fase 7.2)
3. **GET /api/v1/workers** (Fase 7.3)
4. **GET /api/v1/appointments/worker/today** (Fase 7.4)
5. **CRUD completo de appointments** (Fase 7.5)
6. **GET /api/v1/stats/dashboard** (Fase 7.6)
7. **GET /api/v1/stats/occupancy** (Fase 7.7)

(Los implementaremos progresivamente en siguientes sesiones)

---

## 📋 CHECKLIST DE PROGRESO

### ✅ Completado

- [ ] FASE 0: Preparación
  - [ ] Verificar acceso a base de datos
  - [ ] Backup de datos de Supabase

- [ ] FASE 1: Setup Inicial
  - [ ] Crear estructura de carpetas
  - [ ] Crear requirements.txt
  - [ ] Instalar dependencias
  - [ ] Crear .env y .env.example
  - [ ] Crear .gitignore
  - [ ] Crear config.py
  - [ ] Crear database.py

- [ ] FASE 2: Esquema de Base de Datos
  - [ ] Verificar estado actual de BD
  - [ ] Crear script de esquema SQL
  - [ ] Ejecutar script (crear tablas)

- [ ] FASE 3: Migración de Datos
  - [ ] Crear script de migración
  - [ ] Migrar usuarios
  - [ ] Migrar servicios
  - [ ] Migrar trabajadores
  - [ ] Migrar clientes
  - [ ] Migrar citas

- [ ] FASE 4: Modelos SQLAlchemy
  - [ ] Modelo User
  - [ ] Modelo Service
  - [ ] Modelo Worker
  - [ ] Modelo Client
  - [ ] Modelo Appointment
  - [ ] Modelos restantes

- [ ] FASE 5: Autenticación JWT
  - [ ] Utilidades de seguridad
  - [ ] Dependencias de autenticación
  - [ ] Schemas de autenticación
  - [ ] Router de autenticación

- [ ] FASE 6: App Principal
  - [ ] Crear main.py
  - [ ] Configurar CORS
  - [ ] Ejecutar servidor
  - [ ] Probar health check
  - [ ] Probar login endpoint

### ⏳ Pendiente

- [ ] FASE 7: Endpoints Críticos
- [ ] FASE 8: CRUD Completo
- [ ] FASE 9: Estadísticas
- [ ] FASE 10: Testing
- [ ] FASE 11: Documentación
- [ ] FASE 12: Limpieza de archivos frontend

---

## 🆘 TROUBLESHOOTING

### Error: "Can't connect to MySQL server"

**Solución:**
```python
# Verificar credenciales en .env
# Verificar que el puerto es 3310 (no 3306)
# Verificar que el VPS acepta conexiones remotas
# Verificar firewall de Hostinger
```

### Error: "Access denied for user"

**Solución:**
```sql
-- En el servidor MySQL de Hostinger
GRANT ALL PRIVILEGES ON citas_movil.* TO 'imgenia'@'%';
FLUSH PRIVILEGES;
```

### Error: "ModuleNotFoundError"

**Solución:**
```bash
# Verificar que estás en el entorno virtual
cd backend
venv\Scripts\activate  # Windows
source venv/bin/activate  # Linux/Mac

# Reinstalar dependencias
pip install -r requirements.txt
```

---

## 📚 REFERENCIAS

### Documentación Esencial
- `documentacion/02_API_ENDPOINTS.md` → Especificación completa de API
- `documentacion/03_MIGRACION_BASE_DATOS.md` → Esquema de base de datos
- `documentacion/07_ESTADO_SUPABASE_ACTUAL.md` → Estado actual con Supabase
- `.cursor/rules/backend-agent.mdc` → Reglas y mejores prácticas

### Tecnologías
- FastAPI: https://fastapi.tiangolo.com/
- SQLAlchemy: https://docs.sqlalchemy.org/
- Pydantic: https://docs.pydantic.dev/
- PyJWT: https://pyjwt.readthedocs.io/

---

## ⚠️ NOTAS IMPORTANTES

1. **NO eliminar archivos del frontend** hasta confirmar que el backend funciona
2. **La base de datos está en Hostinger**, no es local
3. **Los usuarios migrados tendrán password temporal "temporal123"** - deben cambiarla
4. **Guardar .env en lugar seguro** - tiene credenciales sensibles
5. **Verificar siempre la conexión** antes de ejecutar operaciones masivas

---

## 🎯 PRÓXIMO PASO

**Comenzar con FASE 1: Setup Inicial**

¿Listo para empezar? Ejecuta:

```bash
mkdir backend
cd backend
# Y sigue los pasos de FASE 1
```

---

**Documento creado:** 28 de Noviembre de 2025  
**Última actualización:** 28 de Noviembre de 2025  
**Versión:** 1.0.0

