#!/bin/bash
set -e

echo "Ждём запуск базы данных..."
sleep 5

echo "Применяем миграции..."
poetry run python manage.py migrate

echo "Запуск сервера..."
exec "$@"
