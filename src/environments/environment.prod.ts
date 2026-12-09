// URL de la API: se toma de window.__XACADEMY_API_URL__ (definida en assets/env.js,
// generada en runtime por el contenedor desde la variable de entorno API_URL).
// El fallback es el backend desplegado en la nube (Render).
const runtimeApiUrl = (globalThis as any).__XACADEMY_API_URL__ as string | undefined;

export const environment = {
  production: true,
  apiUrl: runtimeApiUrl || 'https://xacademy-backend.onrender.com',
};
