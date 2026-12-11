# Proyecto Final UT4: Automatización de Infraestructura con Ansible
## Organización: Arena Pixel Sur (Plataforma de Torneos Gaming & LAN Party)

### 1. Escenario y Situación Ficticia
**Arena Pixel Sur** es una organización dedicada a la organización de torneos de deportes electrónicos (*eSports*) y eventos presenciales (*LAN Parties*) en el sur de España. Ante el crecimiento de participantes y la necesidad de desplegar entornos de competición de forma rápida, homogénea y sin errores manuales antes de cada torneo, el departamento de sistemas ha decidido automatizar toda su infraestructura mediante **Ansible**.

El objetivo de esta automatización es que, partiendo de servidores limpios, se pueda configurar en cuestión de segundos tanto el portal web informativo de los torneos como el nodo interno encargado de las copias de seguridad.

---

### 2. Arquitectura de la Infraestructura
La infraestructura se ha desplegado en un entorno de contenedores aislado (**Docker**) compuesto por un **nodo de control** y **dos nodos gestionados** divididos en distintos grupos funcionales:

* **Nodo de Control (`control`):**
  * **Función:** Servidor central de administración desde donde se ejecutan los playbooks, se validan las buenas prácticas (`ansible-lint`) y se gestionan los secretos mediante *Ansible Vault*.
  * **Herramientas:** Ansible, `ansible-lint`, `sshpass` y cliente OpenSSH.

* **Grupo `web` — Portal de Torneos (`nodo-web`):**
  * **Función:** Servidor frontal encargado de alojar la web pública de *Arena Pixel Sur* (horarios, normativa y estado del torneo activo).
  * **Automatización aplicada:** Instalación de Apache y paquetes base, creación del directorio `/var/www/html`, despliegue de la página del torneo (`index.html`), arranque y habilitación del servicio, generación de la ficha de estado con plantilla **Jinja2** (variables + *ansible_facts*) y consulta del *uptime* registrada con `register` y mostrada con `debug`/`when`.

* **Grupo `servicios` — Servidor de Copias de Seguridad (`nodo-servicios`):**
  * **Función:** Servidor interno encargado de respaldar periódicamente el portal web y de gestionar los usuarios y directorios del sistema de copias.
  * **Automatización aplicada:** Instalación de `rsync` y `cron`, creación del directorio `/opt/arena/backups`, del grupo `backup` y del usuario `operario_backup` mediante bucles (`loop`), programación del respaldo diario con `cron` (que notifica un *handler* para reiniciar el servicio), verificación del directorio con `stat` + `register` y comprobación del espacio en disco con `command` + `when`.

---

### 3. Objetivos Técnicos del Despliegue
1. **Idempotencia garantizada:** Asegurar que tras el despliegue inicial, cualquier ejecución posterior del playbook finalice con `changed=0`.
2. **Seguridad de credenciales:** Ninguna contraseña o clave sensible aparece en texto plano en el repositorio; todas se gestionan cifradas con *Ansible Vault*.
3. **Calidad y estandarización:** Uso estricto de nombres completos de módulos (*FQCN*, `ansible.builtin.*`), separación limpia de variables (`group_vars/` y `host_vars/`) y validación sin errores con `ansible-lint`.

---

### 4. Gestión de secretos

Las contraseñas se guardan cifradas en `group_vars/all/vault.yml`. La contraseña del Vault vive en `.vault_pass`, excluido del repositorio mediante `.gitignore`, y `ansible.cfg` la referencia con `vault_password_file` (el contenedor de control la recibe montada desde `docker-compose.yml`). También puede pasarse manualmente con `--ask-vault-pass`.
