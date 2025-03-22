# Используем легковесные образы
FROM node:21.7.2-bookworm-slim AS frontend-builder

WORKDIR /app

# Копируем только файлы package.json и package-lock.json для кеширования
COPY frontend/package.json frontend/package-lock.json ./
RUN npm install -g npm@latest && npm ci --only=production

# Копируем весь frontend-код
COPY frontend/ ./
RUN npm run build

# -----------------------------

FROM python:3.12.3-slim AS backend-builder

WORKDIR /app

# Устанавливаем system-зависимости одним слоем
RUN apt-get update -y && apt-get install -y \
    curl make git build-essential \
    && rm -rf /var/lib/apt/lists/*

# Копируем файлы зависимостей Python и устанавливаем их
COPY pyproject.toml poetry.lock ./
RUN pip install poetry && poetry install --without evaluation --no-root

# -----------------------------

FROM python:3.12.3-slim AS openhands-app

WORKDIR /app

# Создаём пользователя
RUN groupadd app && useradd -l -m -u 42420 -s /bin/bash openhands && \
    usermod -aG app openhands && chown -R openhands:app /app && chmod -R 770 /app

# Копируем файлы проекта и зависимости из backend-builder
COPY --from=backend-builder /app/.venv /app/.venv
COPY --from=backend-builder /app /app

# Копируем сборку frontend
COPY --from=frontend-builder /app/build /frontend

# Копируем исходники проекта
COPY . /app

# Устанавливаем playwright (кешируется на слое)
RUN playwright install --with-deps chromium

# Запускаем сервер автоматически
CMD ["poetry", "run", "python", "-m", "openhands"]
