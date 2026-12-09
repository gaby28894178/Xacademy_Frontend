# Xacademy Frontend

Frontend de Xacademy construido con **Angular 17** + **Tailwind CSS**.

---

## 🚀 Levantar todo con Docker (recomendado)

El stack completo (frontend + backend + base de datos) se levanta desde la carpeta raíz con un solo comando:

```bash
# Desde C:\Users\PC\Desktop\xacademiFront\
docker compose up --build -d
```

Abrí **http://localhost:4200** en el navegador.

Para parar todo:

```bash
docker compose down
```

Para ver logs:

```bash
docker compose logs -f
docker compose logs -f frontend   # solo frontend
docker compose logs -f backend    # solo backend
```

---

## 💻 Correr en local sin Docker

```bash
# 1. Instalar dependencias
npm ci --legacy-peer-deps

# 2. Levantar el servidor de desarrollo
npm start
```

Abrí **http://localhost:4200**. Requiere que el backend esté corriendo por separado.

---

## 🔧 Variable de entorno `API_URL`

La URL de la API se inyecta en **runtime** al arrancar el contenedor, sin recompilar la imagen.
Se configura en el `docker-compose.yml` de la raíz:

```yaml
environment:
  API_URL: /api   # nginx hace proxy internamente a backend:3000
```

| Escenario | `API_URL` |
|---|---|
| Stack completo con Docker (default) | `/api` |
| Solo frontend Docker, backend local | `http://localhost:3000` |
| Solo frontend Docker, backend en la nube | `https://xacademy-backend.onrender.com` |

---

## 🏗️ Build manual

```bash
npm run build
# artefactos en dist/frontend/browser
```

---

## 📦 Scripts

| Comando | Descripción |
|---|---|
| `npm start` | Dev server en http://localhost:4200 |
| `npm run build` | Build de producción |
| `npm test` | Tests unitarios con Karma |

---

## 🗂️ Estructura

```
src/
├── app/
│   ├── core/
│   │   ├── guards/        # auth guard
│   │   ├── interceptors/  # JWT interceptor
│   │   └── services/      # auth, players
│   └── pages/
│       ├── login/
│       ├── players-list/
│       ├── player-create/
│       ├── player-detail/
│       ├── player-edit/
│       └── player-timeline/
├── environments/          # dev / prod
└── assets/
    └── env.js             # generado por el contenedor al arrancar
```
