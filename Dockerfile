# edit this file to use a http server of your choosing

FROM oven/bun:alpine
WORKDIR /app
COPY src/ ./src/
EXPOSE 8081
CMD ["bun", "run", "src/index.ts"]
