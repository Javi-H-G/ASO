#!/bin/bash

echo "===== GESTIÓN DE PROCESOS ====="
echo "1) Listar los procesos de un usuario"
echo "2) Buscar un proceso por nombre"
echo "3) Mostrar los N procesos que más CPU consumen"
echo "4) Cambiar la prioridad de un proceso"
echo "5) Finalizar un proceso"
echo "6) Salir"

read -p "Opción: " input;

case $input in 

    1)
        read  -p "Introduce un nombre: " nombre;
        ps -u $nombre 

    ;;

    2)

        read  -p "Introduce un nombre: " nombre;
        ps -

    ;;

    3)

        ps -eo pid,user,%cpu,comm --sort=-%cpu | head -n 6

    ;;

    4)

        read  -p "Introduce un ID: " nombre;
        renice -p $nombre

    ;;

    5)

        read -p "Introduce el ID del proceso: " nombre;
        kill $nombre

    ;;


    default)

        echo "Parametro invalido"

    ;;


esac