#!/usr/bin/env bash

# Конфигурация
LOG_DIR="/var/log/"
SIZE_THRESHOLD=$((3 * 1024 * 1024 * 1024))  # Размер: 3 ГБ
LOGFILES_TO_TRUNCATE=("syslog" "daemon.log" "auth.log" "kern.log" "user.log" "messages")

# Проверка, не запущен ли скрипт повторно
LOCKFILE="/var/run/clean_logs.lock"
if [[ -e "$LOCKFILE" ]]; then
    echo "Script is already running. Exiting..."
    exit 1
fi
trap 'rm -f "$LOCKFILE"' EXIT
touch "$LOCKFILE"

# Функции
truncate_log() {
    local file="$1"
    echo "Truncating $file ..."
    >"$file"
}

remove_log() {
    local file="$1"
    echo "Removing $file: $(stat -c %s "$file") bytes"
    rm -f "$file"
}

process_logs() {
    local log_dir="$1"
    find "$log_dir" -type f -size +"$SIZE_THRESHOLD" ! -name "*.gz" ! -name "*.xz" | while read -r file; do
        local filename=$(basename "$file")
        if [[ " ${LOGFILES_TO_TRUNCATE[@]} " =~ " ${filename} " ]]; then
            truncate_log "$file"
        else
            remove_log "$file"
        fi
    done
}

# Основной процесс
echo "--- $(date +%Y-%m-%d %H:%M:%S) ---"
process_logs "$LOG_DIR"
