// Set by /config.js in the container; the VITE_ variables are for `npm run dev`.
const runtime = window.__TEKNABOX__ ?? {}

export const API_BASE = runtime.apiBase ?? import.meta.env.VITE_API_BASE ?? ''
export const WS_BASE = runtime.wsBase ?? import.meta.env.VITE_WS_BASE ?? ''
