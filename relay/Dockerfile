FROM node:22-alpine
WORKDIR /app
COPY . .
RUN npm test
USER node
ENV PORT=8080
EXPOSE 8080
CMD ["node", "server.mjs"]
