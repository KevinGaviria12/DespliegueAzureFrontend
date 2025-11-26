# 🚀 Despliegue Frontend Angular en Azure VM

## 📋 Configuración actual

- **VM IP**: `20.80.251.111`
- **Backend Puerto**: `8082`
- **Frontend Puerto**: `8083`
- **Usuario VM**: `azureuser`

## 🔧 Paso 1: Preparar el proyecto localmente

La configuración ya está lista con:
- Backend URL: `http://20.80.251.111:8082/api`
- Puerto frontend: `8083`

## 📤 Paso 2: Copiar proyecto a la VM

Desde tu PC (PowerShell), ejecuta:

```powershell
# Copiar todo el proyecto frontend a la VM
scp -r "C:\Users\ASUS\OneDrive\Escritorio\frontend" azureuser@20.80.251.111:/home/azureuser/
```

**Nota:** Si ya copiaste el proyecto antes, puedes actualizarlo:

```powershell
# Solo copiar archivos modificados
scp -r "C:\Users\ASUS\OneDrive\Escritorio\frontend\*" azureuser@20.80.251.111:/home/azureuser/frontend/
```

## 🐳 Paso 3: Construir y ejecutar en la VM

Conéctate a la VM:

```powershell
ssh azureuser@20.80.251.111
```

Una vez dentro de la VM, ejecuta:

```bash
# Ir al directorio del proyecto
cd ~/frontend

# Eliminar contenedor anterior si existe
sudo docker rm -f adso-frontend 2>/dev/null || true

# Construir la imagen Docker
sudo docker build -t adso-frontend:latest .

# Ejecutar el contenedor en el puerto 8083
sudo docker run -d \
  --name adso-frontend \
  --restart unless-stopped \
  -p 8083:80 \
  adso-frontend:latest

# Verificar que el contenedor está corriendo
sudo docker ps | grep adso-frontend

# Verificar que responde
curl -I http://localhost:8083/
```

## ✅ Paso 4: Verificar el despliegue

### Desde la VM:

```bash
# Ver logs del contenedor
sudo docker logs adso-frontend

# Ver logs en tiempo real
sudo docker logs -f adso-frontend

# Verificar respuesta HTTP
curl http://localhost:8083/
```

### Desde tu navegador:

Abre: **`http://20.80.251.111:8083`**

Deberías ver tu aplicación Angular cargando.

## 🔍 Verificar conexión Backend-Frontend

1. Abre el navegador en: `http://20.80.251.111:8083`
2. Abre las DevTools (F12) > Console y Network
3. Intenta hacer login o cualquier acción que llame al backend
4. Verifica que las peticiones vayan a `http://20.80.251.111:8082/api/*`
5. Deberías ver respuestas 200 OK

## 🛡️ Paso 5: Configurar firewall de Azure (si es necesario)

Si no puedes acceder desde tu navegador, asegúrate de que el puerto 8083 esté abierto:

```bash
# En la VM, verificar reglas de firewall
sudo ufw status

# Permitir puerto 8083 si está bloqueado
sudo ufw allow 8083/tcp
```

**En el Portal de Azure:**
1. Ve a tu VM > Networking > Inbound port rules
2. Agrega regla para el puerto **8083** TCP

## 🔄 Actualizar la aplicación después de cambios

Cuando hagas cambios en el código:

```bash
# En tu PC - Copiar archivos actualizados
scp -r "C:\Users\ASUS\OneDrive\Escritorio\frontend\src" azureuser@20.80.251.111:/home/azureuser/frontend/

# En la VM - Reconstruir y reiniciar
cd ~/frontend
sudo docker build -t adso-frontend:latest .
sudo docker restart adso-frontend
```

O si prefieres recrear el contenedor:

```bash
sudo docker stop adso-frontend
sudo docker rm adso-frontend
sudo docker run -d --name adso-frontend --restart unless-stopped -p 8083:80 adso-frontend:latest
```

## 🐛 Troubleshooting

### El contenedor no inicia

```bash
# Ver logs de error
sudo docker logs adso-frontend

# Verificar que no haya otro proceso en el puerto 8083
sudo lsof -i :8083
sudo netstat -tlnp | grep 8083
```

### Frontend no se conecta al backend

1. **Verificar URL del backend:**
   ```bash
   # En la VM
   curl http://localhost:8082/api/auth/login -X POST \
     -H "Content-Type: application/json" \
     -d '{"email":"test@test.com","password":"test123"}'
   ```

2. **Verificar CORS en el backend:**
   El backend debe permitir peticiones desde `http://20.80.251.111:8083`

3. **Ver errores en el navegador:**
   - Abre DevTools (F12) > Console
   - Busca errores de CORS o conexión

### Puertos ya en uso

```bash
# Ver qué está usando el puerto 8083
sudo lsof -i :8083

# Matar proceso si es necesario
sudo kill -9 <PID>

# O detener contenedor
sudo docker stop adso-frontend
```

## 📊 Comandos útiles

```bash
# Ver todos los contenedores
sudo docker ps -a

# Ver logs
sudo docker logs -f adso-frontend

# Entrar al contenedor
sudo docker exec -it adso-frontend sh

# Ver uso de recursos
sudo docker stats adso-frontend

# Reiniciar contenedor
sudo docker restart adso-frontend

# Detener contenedor
sudo docker stop adso-frontend

# Eliminar contenedor
sudo docker rm adso-frontend

# Eliminar imagen
sudo docker rmi adso-frontend:latest
```

## 🌐 URLs finales

- **Frontend**: http://20.80.251.111:8083
- **Backend**: http://20.80.251.111:8082
- **API Base**: http://20.80.251.111:8082/api

## ✨ Arquitectura actual

```
┌─────────────────────────────────────────────┐
│         Azure VM (20.80.251.111)           │
│                                             │
│  ┌─────────────────┐   ┌─────────────────┐ │
│  │   Frontend      │   │    Backend      │ │
│  │   (Angular)     │──▶│    (Spring)     │ │
│  │   Puerto: 8083  │   │   Puerto: 8082  │ │
│  │   (Docker)      │   │   (Docker)      │ │
│  └─────────────────┘   └─────────────────┘ │
│                              │              │
│                              ▼              │
│                        ┌──────────┐         │
│                        │PostgreSQL│         │
│                        │(Docker)  │         │
│                        └──────────┘         │
└─────────────────────────────────────────────┘
```

## 🎯 Script completo de despliegue

Guarda esto como `deploy.sh` en la VM:

```bash
#!/bin/bash

# Script de despliegue del frontend
echo "🚀 Desplegando frontend Angular..."

# Detener y eliminar contenedor anterior
echo "🛑 Deteniendo contenedor anterior..."
sudo docker rm -f adso-frontend 2>/dev/null || true

# Construir imagen
echo "🔨 Construyendo imagen Docker..."
sudo docker build -t adso-frontend:latest . || {
    echo "❌ Error al construir la imagen"
    exit 1
}

# Ejecutar contenedor
echo "▶️  Iniciando contenedor..."
sudo docker run -d \
  --name adso-frontend \
  --restart unless-stopped \
  -p 8083:80 \
  adso-frontend:latest || {
    echo "❌ Error al iniciar el contenedor"
    exit 1
}

# Esperar 2 segundos
sleep 2

# Verificar
echo "✅ Verificando despliegue..."
if sudo docker ps | grep -q adso-frontend; then
    echo "✅ Frontend desplegado correctamente en puerto 8083"
    echo "🌐 Accede en: http://20.80.251.111:8083"
    sudo docker logs --tail 20 adso-frontend
else
    echo "❌ Error: El contenedor no está corriendo"
    sudo docker logs adso-frontend
    exit 1
fi
```

Hazlo ejecutable:

```bash
chmod +x deploy.sh
./deploy.sh
```
