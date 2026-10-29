#!/bin/bash
menu() {
echo "===== GESTIÓN DE PROCESOS ====="
echo "1) Listar los procesos de un usuario"
echo "2) Buscar un proceso por nombre"
echo "3) Mostrar los N procesos que más CPU consumen"
echo "4) Cambiar la prioridad de un proceso"
echo "5) Finalizar un proceso"
echo "6) Salir"
read -p "Opción: " input;
}

clear

while true; do

menu

case $input in 

    1)
        read  -p "Introduce un nombre: " nombre;
        ps -u $nombre 

    ;;

    2)
        read  -p "Introduce un nombre: " nombre;
        procesos=$(ps -C $nombre -o pid,user,%cpu,cmd)
        echo "$procesos"
    ;;

    3)
        read -p "Indique un numero (por defecto: 5)" numero;
        if [[ -z $numero ]]; then
            numero=5;
        fi
        ps -eo pid,user,%cpu,comm --sort=-%cpu | head -n $numero
    ;;

    4)
        read  -p "Introduce un ID: " nombre;
        renice -p $nombre
    ;;

    5)
        read -p "Introduce el ID del proceso: " nombre;
        kill $nombre
    ;;

    6)
        echo "Adios"
        exit 0
    ;;


    *)
        echo "Parametro invalido"
    ;;

esac

done