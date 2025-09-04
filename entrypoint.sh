#!/bin/bash

# Функция для проверки доступности порта с помощью Python
wait_for_port() {
    local host=$1
    local port=$2
    local name=$3
    
    echo "Waiting for $name ($host:$port)..."
    while ! python -c "import socket; s = socket.socket(socket.AF_INET, socket.SOCK_STREAM); s.settimeout(1); s.connect(('$host', $port)); s.close()" 2>/dev/null; do
        sleep 1
    done
    echo "$name is ready!"
}

# Ожидаем доступность БД
wait_for_port postgres 5432 "PostgreSQL"

# Ожидаем доступность Redis (если нужно)
wait_for_port redis 6379 "Redis"

# Запускаем миграции
python migrations/create_tables.py

# Запускаем основное приложение
exec python main.py