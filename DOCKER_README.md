# Frontend Angular - Docker

Este proyecto está dockerizado y listo para conectarse con el backend desplegado en tu máquina virtual.

## 📋 Prerequisitos

- Docker instalado en tu sistema
- Docker Compose (opcional, pero recomendado)
- Backend desplegado y accesible

## 🚀 Configuración

### 1. Configurar la URL del backend

Edita el archivo `src/environments/environment.ts` y cambia la URL del API según tu backend:

```typescript
export const environment = {
  production: true,
  apiUrl: 'http://TU_IP_VM:3005/api'  // Cambia TU_IP_VM por la IP de tu máquina virtual
};
```

**Ejemplos:**
- Si el backend está en la misma máquina: `http://localhost:3005/api`
- Si el backend está en otra VM: `http://192.168.1.100:3005/api`
- Si tienes un dominio: `http://mibackend.com:3005/api`

## 🐳 Construir y ejecutar con Docker

### Opción 1: Docker Compose (Recomendado)

```bash
# Construir y ejecutar
docker-compose up -d

# Ver logs
docker-compose logs -f

# Detener
docker-compose down
```

### Opción 2: Docker manual

```bash
# Construir la imagen
docker build -t angular-frontend .

# Ejecutar el contenedor
docker run -d -p 4200:80 --name angular-frontend angular-frontend

# Ver logs
docker logs -f angular-frontend

# Detener y eliminar
docker stop angular-frontend
docker rm angular-frontend
```

## 🌐 Acceder a la aplicación

Una vez que el contenedor esté corriendo, accede a:

```
http://localhost:4200
```

## 🔧 Configuración avanzada

### Cambiar el puerto

Para cambiar el puerto en el que se expone la aplicación, modifica el archivo `docker-compose.yml`:

```yaml
ports:
  - "PUERTO_DESEADO:80"  # Ejemplo: "8080:80"
```

### Conectar frontend y backend en la misma red Docker

Si tu backend también está en Docker, puedes conectarlos en la misma red:

1. En `docker-compose.yml`, asegúrate de que ambos servicios estén en la misma red
2. Usa el nombre del servicio del backend como hostname en lugar de IP

Ejemplo:

```yaml
version: '3.8'

services:
  backend:
    # configuración de tu backend
    container_name: backend-api
    networks:
      - app-network

  frontend:
    build: .
    ports:
      - "4200:80"
    depends_on:
      - backend
    networks:
      - app-network

networks:
  app-network:
    driver: bridge
```

Luego en `src/environments/environment.ts`:
```typescript
apiUrl: 'http://backend-api:3005/api'
```

## 🛠️ Troubleshooting

### El frontend no puede conectarse al backend

1. **Verifica que el backend esté corriendo:**
   ```bash
   curl http://TU_IP:3005/api/health  # o el endpoint que tengas
   ```

2. **Verifica la configuración de CORS en el backend:**
   El backend debe permitir peticiones desde el origen del frontend

3. **Verifica la URL en environment.ts:**
   Asegúrate de que la IP y puerto sean correctos

### Error de construcción de Docker

```bash
# Limpiar caché de Docker
docker builder prune -a

# Reconstruir sin caché
docker-compose build --no-cache
```

### Ver logs del contenedor

```bash
# Con docker-compose
docker-compose logs -f frontend

# Con docker
docker logs -f angular-frontend
```

## 📝 Estructura de archivos Docker

```
frontend/
├── Dockerfile              # Definición de la imagen Docker
├── docker-compose.yml      # Orquestación con Docker Compose
├── .dockerignore          # Archivos excluidos del build
├── nginx.conf             # Configuración del servidor Nginx
└── src/
    └── environments/
        └── environment.ts # Configuración de la URL del API
```

## 🔄 Actualizar la aplicación

Después de hacer cambios en el código:

```bash
# Reconstruir y reiniciar
docker-compose up -d --build

# O con Docker manual
docker build -t angular-frontend .
docker stop angular-frontend
docker rm angular-frontend
docker run -d -p 4200:80 --name angular-frontend angular-frontend
```

## 📦 Producción

Para desplegar en producción:

1. Actualiza `environment.ts` con la URL de producción
2. Reconstruye la imagen
3. Usa un proxy reverso (nginx, traefik) si es necesario
4. Configura SSL/TLS para HTTPS

## 💡 Comandos útiles

```bash
# Ver contenedores corriendo
docker ps

# Entrar al contenedor
docker exec -it angular-frontend sh

# Ver uso de recursos
docker stats angular-frontend

# Eliminar imagen
docker rmi angular-frontend
```
