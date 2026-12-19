# LegalSense MCP 0.6.0 - gehoste server (Azure Container Apps / App Service)
FROM node:22-alpine
WORKDIR /app
ENV NODE_ENV=production \
    MCP_TRANSPORT=http \
    PORT=3000 \
    LEGALSENSE_USER_MODE=per-user \
    MCP_AUTH=entra \
    LEGALSENSE_CACHE=postgres \
    LEGALSENSE_TOKEN_STORE=/data/legalsense-tokens.json
COPY azure/package.json ./
RUN npm install --omit=dev --no-audit --no-fund
COPY server/index.js ./server/index.js
RUN mkdir -p /data && chown -R node:node /data /app
USER node
EXPOSE 3000
HEALTHCHECK CMD wget -qO- http://127.0.0.1:3000/health || exit 1
CMD ["node", "server/index.js", "--http"]
