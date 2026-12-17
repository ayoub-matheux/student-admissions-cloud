FROM node:20-alpine

WORKDIR /usr/src/app

COPY package*.json ./
RUN npm ci --omit=dev && npm install aws-sdk --no-save

COPY . .

ENV APP_PORT=3000
EXPOSE 3000

CMD ["node", "index.js"]
