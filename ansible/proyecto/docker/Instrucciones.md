## Despliegue del entorno en otro equipo

Para levantar el laboratorio de **Arena Pixel Sur** en otro ordenador:

Nota: la contraseña del nodo de control es "ansible"

1. **Clonar o copiar el repositorio** y situarse en la carpeta del proyecto:
   ```bash
   cd ansible/proyecto
   ```

2. **Configurar la contraseña de Ansible Vault** (este fichero no se incluye en el repositorio por seguridad):
   ```bash
   echo "TU_CONTRASEÑA_VAULT" > .vault_pass
   chmod 600 .vault_pass
   ```

3. **Construir las imágenes y levantar los contenedores** (`control`, `nodo-web` y `nodo-servicios`):
   ```bash
   docker compose up -d --build
   ```

4. **Acceder al nodo de control** (la carpeta del proyecto se monta automáticamente en `/proyecto`):
   ```bash
   docker exec -it arena-control bash
   ```

5. **Ejecutar el playbook** desde `/proyecto`:
   ```bash
   ansible-playbook playbook.yml
   ```

### Reiniciar o limpiar el entorno
Para detener y eliminar los contenedores (sin perder los archivos locales del proyecto):
```bash
docker compose -f docker/docker-compose.yml down
```