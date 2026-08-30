FROM node:lts-alpine@sha256:e67514e5d0f6c46656005e1b693b2ec9d52e80b641307de684d4a015ba7a4eaf

WORKDIR /app

COPY package.json server.js ./

EXPOSE 8000

CMD ["node", "server.js"]