# Etapa 1: Build
FROM dart:stable AS build

WORKDIR /app

# Copia os arquivos de dependências primeiro (para cache)
COPY pubspec.* ./

# Baixa as dependências
RUN dart pub get

# Copia o resto do código
COPY . .

# Compila o executável
RUN dart compile exe bin/main.dart -o bin/bot

# Etapa 2: Runtime (imagem mínima)
FROM debian:bookworm-slim

# Instala certificados SSL (necessário para HTTPS)
RUN apt-get update && \
    apt-get install -y ca-certificates && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Copia o executável compilado
COPY --from=build /app/bin/bot /app/bin/bot

# Copia o arquivo .env (se existir)
COPY .env* ./

# Executa o bot
CMD ["./bin/bot"]
