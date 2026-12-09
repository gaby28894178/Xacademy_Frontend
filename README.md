# Xacademy Frontend

Frontend de Xacademy construido con **Angular 17** + **Tailwind CSS**.

---

## ⚠️ Por qué existe la opción local con Docker

El backend de producción está desplegado en **Render** (plan gratuito). Render apaga
el servidor automáticamente después de 15 minutos de inactividad y lo vuelve a
levantar con la primera petición, lo que genera **cold starts de 30–60 segundos**
donde la app parece no responder. Además, con tráfico concurrente o en horarios
pico, el servicio puede caerse o responder muy lento.

Para evitar esa dependencia durante el desarrollo y el testing, armamos un
**stack local completo con Docker** que corre todo en tu máquina: base de datos
PostgreSQL, backend NestJS y frontend Angular servido por nginx. No depende de
internet ni de terceros, arranca en segundos y tiene datos de prueba precargados.

### Cómo funciona el stack

```
Tu navegador (localhost:4200)
        │
        ▼
┌───────────────────┐
│  nginx (frontend) │  ← sirve la app Angular compilada
│   puerto 4200     │
└────────┬──────────┘
         │  /api/* → proxy interno
         ▼
┌───────────────────┐
│ NestJS (backend)  │  ← API REST + JWT auth
│   puerto 3000     │     corre seed al arrancar
│   (interno)       │
└────────┬──────────┘
         │
         ▼
┌───────────────────┐
│   PostgreSQL 16   │  ← base de datos persistente
│   puerto 5432     │     volumen: postgres_data
│   (interno)       │
└───────────────────┘
```

- El **frontend** no habla directamente con el backend por red. Las llamadas a
  `/api/` las intercepta nginx y las redirige al contenedor `backend:3000`
  internamente, así el navegador nunca necesita acceder a ese puerto.
- La **base de datos** persiste en un volumen Docker (`postgres_data`), así los
  datos sobreviven reinicios. Para borrarla: `docker compose down -v`.
- Al arrancar, el **backend corre un seed** que crea el usuario demo y los
  jugadores de prueba si no existen todavía.

---

## 🚀 Levantar todo con Docker (recomendado)

El stack completo (frontend + backend + base de datos) se levanta desde la carpeta raíz con un solo comando:

```bash
# Desde C:\Users\PC\Desktop\xacademiFront\
docker compose up --build -d
```

Abrí **http://localhost:4200** en el navegador.

### Datos de prueba

Al arrancar el backend se crean automáticamente el usuario demo y los jugadores de muestra:

**Usuario**

| Email | Contraseña |
|---|---|
| `demo@xacademy.com` | `demo1234` |

**Jugadores**

| Jugador | Club | Overall | Posición |
|---|---|---|---|
| L. Messi | Inter Miami CF | 90 | RW, CF, ST |
| Cristiano Ronaldo | Al Nassr FC | 88 | ST, LW |
| K. Mbappé | Real Madrid CF | 91 | ST, LW |
| E. Haaland | Manchester City | 91 | ST |
| V. van Dijk | Liverpool FC | 89 | CB |
| A. Putellas | FC Barcelona | 91 | CAM, CM |

Cada jugador tiene estadísticas por versión FIFA (2019–2023) para ver la evolución en el timeline.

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
