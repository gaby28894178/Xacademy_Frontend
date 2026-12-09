FROM node:20-alpine AS builder
WORKDIR /app
COPY package*.json ./
RUN npm ci --legacy-peer-deps
COPY . .
RUN npm run build

FROM nginx:alpine
COPY --from=builder /app/dist/frontend/browser /usr/share/nginx/html
COPY nginx.conf /etc/nginx/conf.d/default.conf

# URL de la API: configurable en runtime con la variable de entorno API_URL.
# Por defecto apunta al backend desplegado en la nube (Render).
# Para correr local con backend en el host: -e API_URL=http://host.docker.internal:3000
#   (o simplemente http://localhost:3000, ya que el navegador corre en el host)
ENV API_URL=https://xacademy-backend.onrender.com

EXPOSE 80

# Al arrancar, sobrescribe env.js con el valor de API_URL y levanta nginx
CMD ["sh", "-c", "echo \"window.__XACADEMY_API_URL__ = '$API_URL';\" > /usr/share/nginx/html/assets/env.js && nginx -g 'daemon off;'"]
