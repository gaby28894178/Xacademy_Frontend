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

Cuando ejecutás `docker compose up`, Docker levanta **3 contenedores** que se
comunican entre sí en una red privada interna. Desde tu máquina solo ves el
puerto 4200 (frontend). Los puertos del backend y la base de datos son
**internos** — el navegador nunca los toca directamente.

```
Tu navegador (localhost:4200)
        │
        ▼
┌─────────────────────────────────────────────┐
│            CONTENEDOR: frontend             │
│   nginx sirve la app Angular compilada      │
│   puerto externo: 4200 → interno: 80        │
│                                             │
│   Cuando el JS llama a /api/players,        │
│   nginx intercepta ese path y hace          │
│   un proxy_pass al contenedor backend       │
└────────────────────┬────────────────────────┘
                     │  proxy interno /api/ → http://backend:3000/
                     ▼
┌─────────────────────────────────────────────┐
│            CONTENEDOR: backend              │
│   NestJS (Node.js) — API REST + JWT auth    │
│   puerto interno: 3000 (no expuesto)        │
│                                             │
│   Al arrancar corre el seed:                │
│   · crea usuario demo@xacademy.com          │
│   · crea 6 jugadores con stats FIFA         │
│   Luego queda escuchando peticiones         │
└────────────────────┬────────────────────────┘
                     │  TypeORM → PostgreSQL
                     ▼
┌─────────────────────────────────────────────┐
│            CONTENEDOR: postgres             │
│   PostgreSQL 16 — base de datos             │
│   puerto interno: 5432 (no expuesto)        │
│                                             │
│   Datos guardados en volumen Docker         │
│   "postgres_data" → sobreviven reinicios    │
└─────────────────────────────────────────────┘
```

**El flujo de una petición paso a paso:**

1. Abrís `http://localhost:4200` → nginx devuelve el `index.html` con la app Angular.
2. Angular arranca en el navegador y hace una llamada HTTP a `/api/auth/login`.
3. Esa URL es relativa, así que va a `http://localhost:4200/api/auth/login`.
4. nginx recibe esa petición, ve que empieza con `/api/` y la redirige internamente
   a `http://backend:3000/auth/login` (dentro de la red Docker).
5. NestJS procesa la petición, consulta PostgreSQL y devuelve la respuesta.
6. nginx le reenvía la respuesta al navegador.

El navegador en ningún momento sabe que existe un servidor en el puerto 3000.
Todo pasa por el puerto 4200.

**Por qué el backend no tiene puerto expuesto — y qué significa para vos:**

El backend corre **solo dentro de la red Docker**. Desde tu máquina no podés
abrir `localhost:3000` porque ese puerto no está mapeado al host — es intencional,
toda comunicación pasa por nginx en el puerto 4200.

> **Importante:** para usar la app solo necesitás abrir **http://localhost:4200**.
> No necesitás acceder al backend directamente. El login, la carga de jugadores
> y todo lo demás funciona a través de ese único puerto.

Si querés acceder al backend directamente desde tu host (por ejemplo para probar
endpoints en Postman o ver la documentación Swagger), tenés que exponer el puerto
temporalmente. Editá el `docker-compose.yml` de la raíz:

```yaml
backend:
  expose:
    - "3000"      # ← reemplazá esta línea por la de abajo
  ports:
    - "3000:3000" # ← así el puerto queda accesible desde tu máquina
```

Luego reiniciá:

```bash
docker compose up -d
```

Y abrís `http://localhost:3000/api/docs` para ver Swagger.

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

> **Fuente de los datos:** los valores de overall, pace, shooting, passing, dribbling,
> defending, physic y demás atributos provienen de [SoFIFA](https://sofifa.com),
> la base de datos de referencia para las versiones del videojuego EA Sports FIFA / FC.
> SoFIFA recopila y mantiene las estadísticas de cada jugador edición por edición
> desde 2007. Las fotos de los jugadores también se sirven desde su CDN
> (`cdn.sofifa.net`). Los datos usados en el seed son de carácter ilustrativo
> y no representan valores oficiales de EA Sports.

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
