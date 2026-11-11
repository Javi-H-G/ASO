#!/bin/bash

# Comprobar si se pasa la carpeta remota como parámetro
if [ -z "$1" ]; then
    echo "Uso: $0 <carpeta_remota>"
    echo "Ejemplo: $0 datos/facturas"
    exit 1
fi

CARPETA_REMOTA="$1"
DESTINO_BASE="$HOME/backups"
DESTINO="$DESTINO_BASE/espejo"
LOG_FILE="$DESTINO_BASE/backup.log"

# Función para comprobar si el servidor responde sin pedir contraseña
comprobar_conexion() {
    ssh -o BatchMode=yes -o ConnectTimeout=5 servidor true &>/dev/null
    return $?
}

# Crear el directorio base de backups si no existe
mkdir -p "$DESTINO_BASE"

# Verificar conexión antes de copiar
if ! comprobar_conexion; then
    echo "Error: El servidor no responde o requiere contraseña."
    echo "$(date +"%F %T") - Carpeta: $CARPETA_REMOTA - Estado: ERROR (Conexión fallida)" >> "$LOG_FILE"
    exit 1
fi

# Crear directorio espejo y ejecutar rsync (con barra final en el origen)
mkdir -p "$DESTINO"
echo "Iniciando sincronización de la carpeta '$CARPETA_REMOTA' con rsync..."
rsync -av "servidor:$CARPETA_REMOTA/" "$DESTINO/"

# Comprobar si la copia fue exitosa
if [ $? -eq 0 ]; then
    echo "Sincronización realizada con éxito en $DESTINO"
    echo "$(date +"%F %T") - Carpeta: $CARPETA_REMOTA (rsync) - Estado: ÉXITO" >> "$LOG_FILE"
else
    echo "Error durante la sincronización con rsync."
    echo "$(date +"%F %T") - Carpeta: $CARPETA_REMOTA (rsync) - Estado: ERROR (Fallo en rsync)" >> "$LOG_FILE"
    exit 1
fi