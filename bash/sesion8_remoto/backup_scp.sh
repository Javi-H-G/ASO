#!/bin/bash


if [ -z "$1" ]; then
    echo "Uso: $0 <carpeta_remota>"
    echo "Ejemplo: $0 datos/facturas"
    exit 1
fi

CARPETA_REMOTA="$1"
DESTINO_BASE="$HOME/backups"
FECHA=$(date +"%F_%H-%M")
DESTINO="$DESTINO_BASE/datos_$FECHA"
LOG_FILE="$DESTINO_BASE/backup.log"

comprobar_conexion() {
    ssh -o BatchMode=yes -o ConnectTimeout=5 servidor true &>/dev/null
    return $?
}


mkdir -p "$DESTINO_BASE"


if ! comprobar_conexion; then
    echo "Error: El servidor no responde o requiere contraseña."
    echo "$(date +"%F %T") - Carpeta: $CARPETA_REMOTA - Estado: ERROR (Conexión fallida)" >> "$LOG_FILE"
    exit 1
fi


mkdir -p "$DESTINO"
echo "Iniciando copia de seguridad de la carpeta '$CARPETA_REMOTA'..."
scp -r "servidor:$CARPETA_REMOTA" "$DESTINO"


if [ $? -eq 0 ]; then
    echo "Copia realizada con éxito en $DESTINO"
    echo "$(date +"%F %T") - Carpeta: $CARPETA_REMOTA - Estado: ÉXITO" >> "$LOG_FILE"
else
    echo "Error durante la transferencia con scp."
    echo "$(date +"%F %T") - Carpeta: $CARPETA_REMOTA - Estado: ERROR (Fallo en scp)" >> "$LOG_FILE"
    exit 1
fi