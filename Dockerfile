# Etapa 1: Build de la aplicación Angular
FROM node:20-alpine AS build

WORKDIR /app

# Copiar archivos de dependencias
COPY package*.json ./

# Instalar dependencias con configuración optimizada para entornos con poca RAM
RUN npm ci --prefer-offline --no-audit --legacy-peer-deps

# Copiar el resto del código
COPY . .

# Build de producción con límite de memoria para evitar congelamiento
RUN NODE_OPTIONS="--max-old-space-size=2048" npm run build -- --configuration production

# Etapa 2: Servidor Nginx para servir la aplicación
FROM nginx:alpine

# Copiar la configuración personalizada de Nginx
COPY nginx.conf /etc/nginx/nginx.conf

# Copiar los archivos compilados desde la etapa de build
COPY --from=build /app/dist/frontend/browser /usr/share/nginx/html

# Exponer el puerto 80
EXPOSE 80

# Comando para iniciar Nginx
CMD ["nginx", "-g", "daemon off;"]
