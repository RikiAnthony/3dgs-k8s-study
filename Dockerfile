FROM node:lts-alpine

WORKDIR /app

COPY package.json server.js ./

EXPOSE 8000

CMD ["node", "server.js"]