# Proyecto Final UT4: Automatización de Infraestructura con Ansible
## Organización: Arena Pixel Sur (Plataforma de Torneos Gaming & LAN Party)

### 1. Escenario y Situación Ficticia
**Arena Pixel Sur** es una organización dedicada a la organización de torneos de deportes electrónicos (*eSports*) y eventos presenciales (*LAN Parties*) en el sur de España. Ante el crecimiento de participantes y la necesidad de desplegar entornos de competición de forma rápida, homogénea y sin errores manuales antes de cada torneo, el departamento de sistemas ha decidido automatizar toda su infraestructura mediante **Ansible**.

El objetivo de esta automatización es que, partiendo de servidores limpios, se pueda configurar en cuestión de segundos tanto el portal web informativo de los torneos como el nodo interno encargado de dar soporte a los servicios de partidas, administración y respaldos.

---

### 2. Arquitectura de la Infraestructura
La infraestructura se ha desplegado en un entorno de contenedores aislado (**Docker**) compuesto por un **nodo de control** y **dos nodos gestionados** divididos en distintos grupos funcionales:

* **Nodo de Control (`control`):**
  * **Función:** Servidor central de administración desde donde se ejecutan los playbooks, se validan las buenas prácticas (`ansible-lint`) y se gestionan los secretos mediante *Ansible Vault*.
  * **Herramientas:** Ansible, `sshpass` y cliente OpenSSH.

* **Grupo `web` — Portal de Torneos (`nodo-web`):**
  * **Función:** Servidor frontal encargado de alojar la web pública de *Arena Pixel Sur* (horarios, normativa y estado del torneo activo).
  * **Automatización aplicada:** Instalación y gestión del servidor web (Apache), despliegue de una página de estado dinámica generada mediante plantilla **Jinja2** (que combina variables de entorno/torneo con *ansible_facts* como el nombre de host, dirección IP y sistema operativo) y recarga automática del servicio mediante *handlers* ante cambios de configuración.

* **Grupo `servicios` — Nodo de Soporte y Partidas (`nodo-servicios`):**
  * **Función:** Servidor interno destinado a la gestión de árbitros, directorios de configuración de partidas, respaldos y parámetros internos del evento.
  * **Automatización aplicada:** Creación automatizada de cuentas de usuario para árbitros y técnicos mediante bucles (`loop`), aplicación de configuraciones condicionales (`when`) tras comprobar el estado previo del sistema (`register`), y protección de credenciales críticas mediante *Ansible Vault*.

---

### 3. Objetivos Técnicos del Despliegue
1. **Idempotencia garantizada:** Asegurar que tras el despliegue inicial, cualquier ejecución posterior del playbook finalice con `changed=0`.
2. **Seguridad de credenciales:** Ninguna contraseña o clave sensible aparece en texto plano en el repositorio; todas se gestionan cifradas con *Ansible Vault*.
3. **Calidad y estandarización:** Uso estricto de nombres completos de módulos (*FQCN*, `ansible.builtin.*`), separación limpia de variables (`group_vars/` y `host_vars/`) y validación sin errores con `ansible-lint`.
