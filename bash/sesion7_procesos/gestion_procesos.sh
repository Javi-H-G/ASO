#!/bin/bash


# Fichero de registro de acciones.
LOG_FILE="$HOME/gestion_procesos.log"

# Lista los procesos de un usuario, comprobando antes que existe.
listar_usuario() {
    local usuario

    read -r -p "Introduce un nombre de usuario: " usuario

    [[ -n "$usuario" ]] || {
        echo "Error: debes introducir un usuario." >&2
        return 1
    }

    id "$usuario" &>/dev/null || {
        echo "Error: el usuario '$usuario' no existe." >&2
        return 1
    }

    ps -u "$usuario" -o pid,user,%cpu,comm --sort=-%cpu
}

# Busca procesos por nombre y muestra PID, usuario, %CPU y comando.
buscar_proceso() {
    local nombre resultado

    read -r -p "Nombre del proceso: " nombre

    [[ -n "$nombre" ]] || {
        echo "Error: debes introducir un nombre." >&2
        return 1
    }

    resultado=$(ps -C "$nombre" -o pid=,user=,%cpu=,args= 2>/dev/null)

    [[ -n "$resultado" ]] || {
        echo "No hay ningún proceso que coincida con $nombre"
        return 0
    }

    printf '%-8s %-12s %-6s %s\n' "PID" "USUARIO" "%CPU" "COMANDO"
    echo "$resultado"
}

# Muestra los N procesos que más CPU consumen (5 por defecto).
top_cpu() {
    local n="${1:-5}"

    [[ "$n" =~ ^[1-9][0-9]*$ ]] || {
        echo "Error: N debe ser un número entero mayor que 0." >&2
        return 1
    }

    ps -eo pid,user,%cpu,comm --sort=-%cpu | head -n "$((n + 1))"
}

# Cambia el valor nice de un proceso.
cambiar_prioridad() {
    local pid nice comando min=-20 max=19

    read -r -p "PID: " pid
    validar_pid "$pid" || {
        echo "Error: el PID no es válido o no existe." >&2
        return 1
    }

    read -r -p "Nuevo valor nice: " nice

    [[ "$nice" =~ ^-?(0|[1-9][0-9]*)$ ]] || {
        echo "Error: el valor nice debe ser un número entero." >&2
        return 1
    }

    # Si no eres root, el mínimo permitido es 0.
    if [[ $EUID -ne 0 ]]; then
        min=0
    fi

    if (( nice < min || nice > max )); then
        echo "Error: el valor debe estar entre $min y $max" >&2
        return 1
    fi

    comando=$(ps -p "$pid" -o comm=)

    if renice -n "$nice" -p "$pid" >/dev/null; then
        echo "Prioridad del proceso $pid ($comando) cambiada a $nice."
        registrar_log "renice $nice" "$pid" "$comando"
    else
        echo "Error: no se pudo cambiar la prioridad." >&2
        return 1
    fi
}

# Finaliza un proceso con SIGTERM y, si sigue vivo, con SIGKILL.
finalizar_proceso() {
    local pid respuesta comando accion="SIGTERM"

    read -r -p "PID: " pid
    validar_pid "$pid" || {
        echo "Error: el PID no es válido o no existe." >&2
        return 1
    }

    comando=$(ps -p "$pid" -o comm=)

    read -r -p "¿Finalizar $pid ($comando)? (s/n): " respuesta

    [[ "$respuesta" =~ ^[sS]$ ]] || {
        echo "Operación cancelada."
        return 0
    }

    if ! kill -SIGTERM "$pid" 2>/dev/null; then
        echo "Error: no se pudo enviar SIGTERM." >&2
        return 1
    fi

    sleep 3

    # Si sigue vivo, se fuerza con SIGKILL
    if kill -0 "$pid" 2>/dev/null; then
        if ! kill -SIGKILL "$pid" 2>/dev/null; then
            echo "Error: no se pudo enviar SIGKILL." >&2
            return 1
        fi
        accion="SIGKILL"
    fi

    echo "Proceso $pid finalizado con $accion"
    registrar_log "$accion" "$pid" "$comando"
}

# Comprueba que el PID es numérico y que el proceso existe.
validar_pid() {
    local pid="${1:-}"

    [[ "$pid" =~ ^[0-9]+$ ]] || return 1
    ps -p "$pid" >/dev/null 2>&1
}

# Registra una acción en el log con el formato:
# fecha hora - acción - PID - comando
registrar_log() {
    local accion="$1"
    local pid="$2"
    local comando="$3"

    if ! printf '%s - %s - %s - %s\n' \
        "$(date '+%Y-%m-%d %H:%M:%S')" "$accion" "$pid" "$comando" >> "$LOG_FILE" 2>/dev/null; then
        echo "Aviso: no se pudo escribir en $LOG_FILE" >&2
    fi
}

# Muestra el menú y guarda la opción elegida en la variable global 'opcion'.
menu() {
    echo "===== GESTIÓN DE PROCESOS ====="
    echo "1) Listar los procesos de un usuario"
    echo "2) Buscar un proceso por nombre"
    echo "3) Mostrar los N procesos que más CPU consumen"
    echo "4) Cambiar la prioridad de un proceso"
    echo "5) Finalizar un proceso"
    echo "6) Salir"
    read -r -p "Opción: " opcion
}

# Bucle principal: muestra el menú y ejecuta la opción elegida.
while true; do
    clear

    # Si no se puede leer la opción (por ejemplo, con Ctrl+D), se sale.
    if ! menu; then
        echo
        echo "Adiós"
        exit 0
    fi

    case "$opcion" in
        1) listar_usuario ;;
        2) buscar_proceso ;;
        3)
            n=""
            read -r -p "Indique un número (por defecto 5): " n
            top_cpu "${n:-5}"
            ;;
        4) cambiar_prioridad ;;
        5) finalizar_proceso ;;
        6) echo "Adiós"; exit 0 ;;
        *) echo "Opción inválida" >&2 ;;
    esac

    echo
    read -r -p "Pulsa Enter para continuar..." _
done