# ── Stage 1: Build React app ──────────────────────────────────────────────────
FROM --platform=$BUILDPLATFORM node:20-alpine@sha256:fb4cd12c85ee03686f6af5362a0b0d56d50c58a04632e6c0fb8363f609372293 AS builder

WORKDIR /app

COPY package.json package-lock.json ./
RUN npm ci

COPY . .

RUN npm run build

# ── Stage 2: Serve with nginx ─────────────────────────────────────────────────
FROM nginx:alpine@sha256:54f2a904c251d5a34adf545a72d32515a15e08418dae0266e23be2e18c66fefa

# Remove default config
RUN rm /etc/nginx/conf.d/default.conf

# Read when the container starts, so one image works for any domain.
# VITE_API_BASE: HTTPS URL of the API (e.g. https://tekn-api.example.com)
#                Used by enrollment commands and the terminal/bandwidth popups.
# VITE_WS_BASE:  Used by the popups when VITE_API_BASE is empty.
ENV VITE_API_BASE="" VITE_WS_BASE=""

# The nginx image's entrypoint fills in ${VITE_*} and writes conf.d/msp.conf
ENV NGINX_ENVSUBST_FILTER="^VITE_"
COPY docker/nginx.conf /etc/nginx/templates/msp.conf.template

# Writes the same URLs to /config.js for the browser
COPY --chmod=755 docker/write-config.sh /docker-entrypoint.d/40-write-config.sh

# Copy built assets from builder stage
COPY --from=builder /app/dist /usr/share/nginx/html

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
