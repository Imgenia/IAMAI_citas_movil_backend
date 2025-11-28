# Plan de Despliegue en Hostinger VPS
**Plataforma AMO**
**Última actualización:** 25 de Noviembre de 2025

---

## 📋 Requisitos Previos

### VPS Hostinger
- **Plan:** VPS Business o superior (4GB RAM mínimo)
- **Sistema Operativo:** Ubuntu 22.04 LTS
- **Acceso:** SSH root o sudo
- **Dominio:** Configurado y apuntando al VPS

### Conocimientos Requeridos
- Linux básico (comandos, permisos)
- SSH y gestión de servidores
- DNS (configuración de dominios)

---

## 🎯 Arquitectura de Despliegue

```
Internet
    │
    ▼
[Dominio: amo.tu-dominio.com]
    │
    ▼
┌─────────────────────────────────────────┐
│         VPS Hostinger Ubuntu            │
│                                          │
│  ┌────────────────────────────────────┐ │
│  │  Nginx (Puerto 80/443)             │ │
│  │  - Reverse Proxy                   │ │
│  │  - SSL/TLS (Let's Encrypt)         │ │
│  └─────────┬──────────────────────────┘ │
│            │                             │
│            ├─► Frontend (Static files)  │
│            │   /var/www/amo/frontend    │
│            │                             │
│            └─► Backend API (:8000)      │
│                /var/www/amo/backend     │
│                (FastAPI + Uvicorn)      │
│                         │                │
│                         ▼                │
│               ┌──────────────────┐      │
│               │  MySQL 8         │      │
│               │  Puerto: 3306    │      │
│               └──────────────────┘      │
│                                          │
└─────────────────────────────────────────┘
```

---

## 🚀 PARTE 1: Preparación del Servidor

### 1.1 Conexión SSH al VPS

```bash
# Desde tu máquina local
ssh root@tu-ip-del-vps

# O si tienes usuario con sudo
ssh usuario@tu-ip-del-vps
```

### 1.2 Actualizar Sistema

```bash
sudo apt update
sudo apt upgrade -y
sudo apt install -y curl wget git vim ufw
```

### 1.3 Configurar Firewall (UFW)

```bash
# Habilitar UFW
sudo ufw default deny incoming
sudo ufw default allow outgoing

# Permitir SSH (¡IMPORTANTE! No te bloquees)
sudo ufw allow 22/tcp

# Permitir HTTP y HTTPS
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp

# Activar firewall
sudo ufw enable

# Verificar status
sudo ufw status
```

### 1.4 Crear Usuario para la Aplicación

```bash
# Crear usuario amo
sudo adduser amo --disabled-password --gecos ""

# Añadir a grupo sudo (opcional)
sudo usermod -aG sudo amo

# Cambiar a usuario amo
sudo su - amo
```

---

## 🗄️ PARTE 2: Instalación de MySQL

### 2.1 Instalar MySQL Server

```bash
sudo apt install -y mysql-server

# Verificar instalación
mysql --version
```

### 2.2 Configurar MySQL

```bash
# Ejecutar script de seguridad
sudo mysql_secure_installation

# Respuestas recomendadas:
# - Set root password: YES (elige contraseña segura)
# - Remove anonymous users: YES
# - Disallow root login remotely: YES
# - Remove test database: YES
# - Reload privilege tables: YES
```

### 2.3 Crear Base de Datos y Usuario

```bash
# Acceder a MySQL
sudo mysql -u root -p

# Ejecutar dentro de MySQL:
CREATE DATABASE amo CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

CREATE USER 'amo_user'@'localhost' IDENTIFIED BY 'TU_PASSWORD_SEGURA_AQUI';

GRANT ALL PRIVILEGES ON amo.* TO 'amo_user'@'localhost';

FLUSH PRIVILEGES;

EXIT;
```

### 2.4 Importar Esquema de Base de Datos

```bash
# Crear archivo con el esquema (usando script de 03_MIGRACION_BASE_DATOS.md)
nano ~/schema.sql

# Pegar el contenido del script de inicialización completo

# Importar esquema
mysql -u amo_user -p amo < ~/schema.sql

# Verificar
mysql -u amo_user -p amo -e "SHOW TABLES;"
```

---

## 🐍 PARTE 3: Instalación del Backend (Python)

### 3.1 Instalar Python 3.11

```bash
sudo apt install -y python3.11 python3.11-venv python3.11-dev

# Verificar
python3.11 --version
```

### 3.2 Crear Estructura de Directorios

```bash
sudo mkdir -p /var/www/amo/backend
sudo chown -R amo:amo /var/www/amo
```

### 3.3 Clonar o Subir el Código Backend

```bash
cd /var/www/amo/backend

# Opción 1: Clonar desde Git (recomendado)
git clone https://github.com/tu-usuario/amo-backend.git .

# Opción 2: Subir con SCP desde tu máquina local
# (ejecutar desde tu máquina local)
scp -r ./backend/* amo@tu-ip:/var/www/amo/backend/
```

### 3.4 Crear Entorno Virtual

```bash
cd /var/www/amo/backend

python3.11 -m venv venv

source venv/bin/activate
```

### 3.5 Instalar Dependencias

```bash
# Asegurarse de estar en el entorno virtual (debe ver (venv) en el prompt)
pip install --upgrade pip

pip install fastapi uvicorn[standard] sqlalchemy pymysql \
            pydantic pydantic-settings python-jose[cryptography] \
            passlib[bcrypt] python-multipart aiomysql

# O si tienes requirements.txt
pip install -r requirements.txt
```

### 3.6 Configurar Variables de Entorno

```bash
cd /var/www/amo/backend

nano .env
```

```bash
# Contenido del archivo .env
DATABASE_URL=mysql+pymysql://amo_user:TU_PASSWORD_AQUI@localhost:3306/amo
JWT_SECRET_KEY=GENERA_UNA_KEY_SEGURA_DE_256_BITS_AQUI
JWT_ALGORITHM=HS256
JWT_EXPIRE_MINUTES=60
ENVIRONMENT=production
CORS_ORIGINS=https://amo.tu-dominio.com
```

**Generar JWT_SECRET_KEY:**
```bash
python3 -c "import secrets; print(secrets.token_urlsafe(32))"
```

### 3.7 Probar Backend Manualmente

```bash
cd /var/www/amo/backend
source venv/bin/activate

# Ejecutar servidor de desarrollo
uvicorn app.main:app --host 0.0.0.0 --port 8000

# Probar desde otra terminal
curl http://localhost:8000/api/v1/health
```

### 3.8 Crear Servicio Systemd

```bash
sudo nano /etc/systemd/system/amo-backend.service
```

```ini
[Unit]
Description=AMO Backend API (FastAPI)
After=network.target mysql.service

[Service]
Type=simple
User=amo
Group=amo
WorkingDirectory=/var/www/amo/backend
Environment="PATH=/var/www/amo/backend/venv/bin"
ExecStart=/var/www/amo/backend/venv/bin/uvicorn app.main:app --host 127.0.0.1 --port 8000 --workers 4
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
```

```bash
# Recargar systemd
sudo systemctl daemon-reload

# Habilitar servicio (inicia automáticamente al arrancar)
sudo systemctl enable amo-backend

# Iniciar servicio
sudo systemctl start amo-backend

# Verificar status
sudo systemctl status amo-backend

# Ver logs si hay problemas
sudo journalctl -u amo-backend -f
```

---

## ⚛️ PARTE 4: Despliegue del Frontend (React)

### 4.1 Instalar Node.js (en tu máquina local)

```bash
# Asegurarse de tener Node.js 18+ instalado localmente
node --version
npm --version
```

### 4.2 Preparar Build de Producción (Local)

```bash
# En tu máquina local, en el directorio del proyecto
cd /ruta/a/tu/proyecto/frontend

# Crear archivo .env.production
nano .env.production
```

```bash
# Contenido de .env.production
VITE_API_URL=https://amo.tu-dominio.com/api/v1
```

```bash
# Instalar dependencias
npm install

# Construir para producción
npm run build

# Esto genera carpeta dist/ con archivos estáticos
```

### 4.3 Subir Build al Servidor

```bash
# Desde tu máquina local
scp -r ./dist/* amo@tu-ip:/var/www/amo/frontend/

# O usar rsync (más eficiente)
rsync -avz --delete ./dist/ amo@tu-ip:/var/www/amo/frontend/
```

### 4.4 Preparar Directorio en el Servidor

```bash
# En el servidor VPS
sudo mkdir -p /var/www/amo/frontend
sudo chown -R amo:amo /var/www/amo/frontend

# Verificar archivos
ls -la /var/www/amo/frontend
# Debe contener: index.html, assets/, etc.
```

---

## 🌐 PARTE 5: Configuración de Nginx

### 5.1 Instalar Nginx

```bash
sudo apt install -y nginx

# Verificar instalación
nginx -v

# Iniciar Nginx
sudo systemctl start nginx
sudo systemctl enable nginx
```

### 5.2 Crear Configuración del Sitio

```bash
sudo nano /etc/nginx/sites-available/amo
```

```nginx
# Configuración inicial (HTTP solamente, SSL se añade después)
server {
    listen 80;
    server_name amo.tu-dominio.com;

    # Frontend - SPA (Single Page Application)
    root /var/www/amo/frontend;
    index index.html;

    # Configuración para React Router (todas las rutas a index.html)
    location / {
        try_files $uri $uri/ /index.html;
    }

    # Backend API - Reverse Proxy
    location /api/v1/ {
        proxy_pass http://127.0.0.1:8000/api/v1/;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_cache_bypass $http_upgrade;
    }

    # Seguridad - ocultar versión de Nginx
    server_tokens off;

    # Compresión Gzip
    gzip on;
    gzip_types text/plain text/css application/json application/javascript text/xml application/xml application/xml+rss text/javascript;
}
```

### 5.3 Activar Sitio

```bash
# Crear symlink a sites-enabled
sudo ln -s /etc/nginx/sites-available/amo /etc/nginx/sites-enabled/

# Eliminar sitio default
sudo rm /etc/nginx/sites-enabled/default

# Verificar sintaxis
sudo nginx -t

# Recargar Nginx
sudo systemctl reload nginx
```

### 5.4 Verificar Sitio HTTP

```bash
# Desde tu máquina local
curl http://amo.tu-dominio.com

# O abrir en navegador: http://amo.tu-dominio.com
```

---

## 🔒 PARTE 6: Configuración SSL (Let's Encrypt)

### 6.1 Instalar Certbot

```bash
sudo apt install -y certbot python3-certbot-nginx
```

### 6.2 Obtener Certificado SSL

```bash
# Certbot configurará SSL automáticamente en Nginx
sudo certbot --nginx -d amo.tu-dominio.com

# Seguir las instrucciones:
# - Email: tu@email.com
# - Aceptar términos: Yes
# - Compartir email: No (opcional)
# - Redirect HTTP to HTTPS: Yes (recomendado)
```

### 6.3 Verificar Configuración SSL

```bash
# Ver configuración actualizada
sudo nano /etc/nginx/sites-available/amo

# Debe contener bloques de SSL añadidos por Certbot
```

### 6.4 Renovación Automática

```bash
# Certbot instala un cron automático, verificar:
sudo systemctl status certbot.timer

# Probar renovación manualmente
sudo certbot renew --dry-run
```

### 6.5 Verificar HTTPS

```bash
# Desde tu máquina local
curl https://amo.tu-dominio.com

# O abrir en navegador: https://amo.tu-dominio.com
```

---

## 📊 PARTE 7: Monitoreo y Logs

### 7.1 Logs del Backend

```bash
# Ver logs en tiempo real
sudo journalctl -u amo-backend -f

# Ver últimas 100 líneas
sudo journalctl -u amo-backend -n 100

# Ver logs de un período específico
sudo journalctl -u amo-backend --since "2025-11-25 10:00"
```

### 7.2 Logs de Nginx

```bash
# Logs de acceso
sudo tail -f /var/log/nginx/access.log

# Logs de errores
sudo tail -f /var/log/nginx/error.log
```

### 7.3 Logs de MySQL

```bash
# Logs generales (si están habilitados)
sudo tail -f /var/log/mysql/error.log
```

### 7.4 Monitoreo de Recursos

```bash
# CPU y RAM
htop

# O instalar htop si no está disponible
sudo apt install htop

# Espacio en disco
df -h

# Procesos de Python
ps aux | grep python

# Procesos de Nginx
ps aux | grep nginx
```

---

## 🔄 PARTE 8: Actualización y Mantenimiento

### 8.1 Actualizar Backend

```bash
# Conectar al servidor
ssh amo@tu-ip

# Ir al directorio
cd /var/www/amo/backend

# Activar entorno virtual
source venv/bin/activate

# Actualizar código (si usas Git)
git pull origin main

# Instalar nuevas dependencias si las hay
pip install -r requirements.txt

# Reiniciar servicio
sudo systemctl restart amo-backend

# Verificar
sudo systemctl status amo-backend
```

### 8.2 Actualizar Frontend

```bash
# En tu máquina local, construir nuevo build
cd /ruta/a/proyecto/frontend
npm run build

# Subir al servidor
rsync -avz --delete ./dist/ amo@tu-ip:/var/www/amo/frontend/

# No requiere reiniciar nada, los cambios son inmediatos
```

### 8.3 Backup de Base de Datos

```bash
# Crear script de backup
nano ~/backup_mysql.sh
```

```bash
#!/bin/bash
DATE=$(date +%Y%m%d_%H%M%S)
BACKUP_DIR="/home/amo/backups"
mkdir -p $BACKUP_DIR

mysqldump -u amo_user -p'TU_PASSWORD' amo | gzip > $BACKUP_DIR/amo_$DATE.sql.gz

# Mantener solo últimos 7 backups
find $BACKUP_DIR -name "amo_*.sql.gz" -mtime +7 -delete

echo "Backup completado: amo_$DATE.sql.gz"
```

```bash
# Dar permisos de ejecución
chmod +x ~/backup_mysql.sh

# Añadir a crontab (ejecutar diariamente a las 2 AM)
crontab -e

# Añadir línea:
0 2 * * * /home/amo/backup_mysql.sh >> /home/amo/backup.log 2>&1
```

### 8.4 Restaurar Backup

```bash
# Descomprimir y restaurar
gunzip < /home/amo/backups/amo_20251125_020000.sql.gz | mysql -u amo_user -p amo
```

---

## ⚡ PARTE 9: Optimizaciones

### 9.1 Configurar Caché de Nginx

```bash
sudo nano /etc/nginx/sites-available/amo
```

```nginx
# Añadir dentro del bloque server {}
location ~* \.(js|css|png|jpg|jpeg|gif|ico|svg|woff|woff2|ttf)$ {
    expires 1y;
    add_header Cache-Control "public, immutable";
}
```

### 9.2 Aumentar Workers de Uvicorn

```bash
sudo nano /etc/systemd/system/amo-backend.service

# Cambiar --workers según CPU disponibles
# Fórmula: (2 x núcleos) + 1
ExecStart=/var/www/amo/backend/venv/bin/uvicorn app.main:app --host 127.0.0.1 --port 8000 --workers 4

sudo systemctl daemon-reload
sudo systemctl restart amo-backend
```

### 9.3 Configurar Swap (si el VPS tiene poca RAM)

```bash
# Crear archivo de swap de 2GB
sudo fallocate -l 2G /swapfile
sudo chmod 600 /swapfile
sudo mkswap /swapfile
sudo swapon /swapfile

# Hacer permanente
echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab

# Verificar
free -h
```

---

## 🔧 PARTE 10: Troubleshooting

### Problema: Backend no inicia

```bash
# Ver logs detallados
sudo journalctl -u amo-backend -n 100 --no-pager

# Verificar que MySQL está corriendo
sudo systemctl status mysql

# Probar conexión a MySQL
mysql -u amo_user -p amo -e "SELECT 1;"

# Verificar puerto 8000 disponible
sudo netstat -tlnp | grep 8000
```

### Problema: Nginx devuelve 502 Bad Gateway

```bash
# Verificar que backend está corriendo
sudo systemctl status amo-backend

# Verificar configuración de Nginx
sudo nginx -t

# Ver logs de error de Nginx
sudo tail -n 50 /var/log/nginx/error.log

# Verificar proxy_pass en configuración
sudo nano /etc/nginx/sites-available/amo
```

### Problema: Frontend no carga (404)

```bash
# Verificar que archivos existen
ls -la /var/www/amo/frontend/

# Verificar permisos
sudo chown -R www-data:www-data /var/www/amo/frontend/
sudo chmod -R 755 /var/www/amo/frontend/

# Verificar configuración de Nginx
sudo nginx -t
sudo systemctl reload nginx
```

### Problema: SSL no funciona

```bash
# Verificar certificados
sudo certbot certificates

# Renovar manualmente si es necesario
sudo certbot renew

# Verificar puerto 443 abierto
sudo ufw status | grep 443
```

### Problema: Bases de datos llena

```bash
# Ver tamaño de la base de datos
mysql -u amo_user -p -e "
SELECT
  table_schema AS 'Database',
  ROUND(SUM(data_length + index_length) / 1024 / 1024, 2) AS 'Size (MB)'
FROM information_schema.tables
WHERE table_schema = 'amo'
GROUP BY table_schema;
"

# Limpiar logs antiguos de MySQL
sudo rm /var/log/mysql/*.log.*.gz

# Limpiar journalctl
sudo journalctl --vacuum-time=7d
```

---

## ✅ Checklist de Despliegue

### Pre-despliegue
- [ ] VPS contratado y configurado
- [ ] Dominio registrado y apuntando al VPS
- [ ] Acceso SSH funcionando
- [ ] Código backend y frontend listos

### Servidor
- [ ] Sistema actualizado
- [ ] Firewall configurado (UFW)
- [ ] Usuario `amo` creado
- [ ] MySQL instalado y configurado
- [ ] Base de datos `amo` creada
- [ ] Esquema importado

### Backend
- [ ] Python 3.11 instalado
- [ ] Código subido a `/var/www/amo/backend`
- [ ] Entorno virtual creado
- [ ] Dependencias instaladas
- [ ] Archivo `.env` configurado
- [ ] Servicio systemd creado y funcionando
- [ ] Backend responde en `http://localhost:8000`

### Frontend
- [ ] Build de producción generado
- [ ] Archivos subidos a `/var/www/amo/frontend`
- [ ] Variable `VITE_API_URL` configurada correctamente

### Nginx
- [ ] Nginx instalado
- [ ] Configuración del sitio creada
- [ ] Sitio activado en sites-enabled
- [ ] HTTP funcionando correctamente

### SSL
- [ ] Certbot instalado
- [ ] Certificado SSL obtenido
- [ ] HTTPS funcionando
- [ ] Redirect HTTP → HTTPS activo

### Post-despliegue
- [ ] Logs monitoreados (sin errores)
- [ ] Backup de MySQL configurado
- [ ] Swap configurado (si aplica)
- [ ] Documentación actualizada con credenciales

---

## 📞 Comandos Útiles de Referencia Rápida

```bash
# Backend
sudo systemctl status amo-backend    # Ver estado
sudo systemctl restart amo-backend   # Reiniciar
sudo journalctl -u amo-backend -f    # Ver logs en tiempo real

# Nginx
sudo nginx -t                         # Verificar configuración
sudo systemctl reload nginx           # Recargar configuración
sudo systemctl restart nginx          # Reiniciar completamente

# MySQL
mysql -u amo_user -p amo              # Conectar a base de datos
sudo systemctl status mysql           # Ver estado

# Monitoreo
htop                                  # CPU y RAM
df -h                                 # Espacio en disco
sudo ufw status                       # Estado del firewall
```

---

## 🎓 Recursos Adicionales

- [Documentación de FastAPI](https://fastapi.tiangolo.com/)
- [Documentación de Nginx](https://nginx.org/en/docs/)
- [Let's Encrypt - Certbot](https://certbot.eff.org/)
- [MySQL 8.0 Reference](https://dev.mysql.com/doc/refman/8.0/en/)
- [Hostinger VPS Tutorial](https://www.hostinger.com/tutorials/vps)

---

## 🔐 Notas de Seguridad Final

1. **NUNCA** subir archivos `.env` a Git
2. **SIEMPRE** usar contraseñas fuertes (mínimo 16 caracteres)
3. **CAMBIAR** credenciales por defecto inmediatamente
4. **ACTUALIZAR** el sistema regularmente (`apt update && apt upgrade`)
5. **MONITOREAR** logs de acceso en busca de actividad sospechosa
6. **CONFIGURAR** fail2ban para proteger SSH
7. **HACER** backups regulares de la base de datos

---

## 📝 Notas Finales

Este plan de despliegue asume:
- VPS limpio con Ubuntu 22.04
- Dominio ya configurado
- Conocimientos básicos de Linux

Para soporte adicional, consultar:
- Documentación de arquitectura: `04_ARQUITECTURA.md`
- Documentación de API: `02_API_ENDPOINTS.md`
- Documentación de base de datos: `03_MIGRACION_BASE_DATOS.md`

---

**¡Despliegue exitoso! Tu aplicación AMO está ahora en producción.**

**Documento vivo:** Se actualizará con mejoras y optimizaciones según evolucione el proyecto.
