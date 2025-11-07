# 🐳 Guía de Docker - Mini LLM Rails

Esta guía te permite ejecutar la aplicación **sin instalar Ruby, Rails, Ollama ni ninguna dependencia** en tu máquina local. Todo corre en Docker.

## 📋 Requisitos previos

Solo necesitas tener instalado:

1. **Docker** - [Instalar Docker](https://docs.docker.com/get-docker/)
2. **Docker Compose** - Viene incluido con Docker Desktop

**¡Eso es todo!** Ollama también se ejecutará en Docker.

## 🚀 Inicio rápido

### 1. Clonar el repositorio

```bash
git clone https://github.com/TU_USUARIO/mini_llm_rails.git
cd mini_llm_rails
```

### 2. Levantar los contenedores

```bash
# Construir y levantar todos los servicios (Rails + Ollama)
docker compose up --build
```

La primera vez tardará unos minutos en:
- Descargar las imágenes de Docker (Ruby y Ollama)
- Instalar las gemas de Rails
- Iniciar Ollama

### 3. Descargar el modelo de Ollama

En otra terminal, ejecuta:

```bash
# Descargar el modelo (esto puede tardar varios minutos)
./setup-ollama.sh
```

O manualmente:

```bash
# Entrar al contenedor de Ollama
docker exec -it ollama bash

# Descargar el modelo
ollama pull deepseek-r1:1.5b

# Salir
exit
```

### 4. Abrir en el navegador

Visita: **http://localhost:3000**

¡Listo! La aplicación está corriendo completamente en Docker sin necesidad de instalar nada en tu máquina.

## 🛠️ Comandos útiles

### Levantar la aplicación

```bash
# En primer plano (ver logs)
docker-compose up

# En segundo plano (detached)
docker-compose up -d

# Reconstruir si cambiaste el Gemfile
docker-compose up --build
```

### Detener la aplicación

```bash
# Detener contenedores
docker-compose down

# Detener y eliminar volúmenes (limpia todo)
docker-compose down -v
```

### Ver logs

```bash
# Ver logs en tiempo real
docker-compose logs -f

# Ver logs solo del servicio web
docker-compose logs -f web
```

### Ejecutar comandos dentro del contenedor

```bash
# Abrir una consola de Rails
docker-compose exec web rails console

# Ejecutar tests
docker-compose exec web bundle exec rspec

# Ejecutar un comando bash
docker-compose exec web bash

# Ver rutas
docker-compose exec web rails routes
```

### Limpiar historial de chat

```bash
# Reiniciar el contenedor limpia la sesión
docker-compose restart web
```

## ⚙️ Configuración

### Variables de entorno

Puedes configurar Ollama creando un archivo `.env` en la raíz del proyecto:

```bash
# Copiar el ejemplo
cp env.example .env

# Editar el archivo .env
nano .env
```

Contenido del `.env`:

```bash
OLLAMA_HOST=http://host.docker.internal:11434
OLLAMA_MODEL=deepseek-r1:1.5b
```

**Nota importante**: Usa `host.docker.internal` en lugar de `localhost` o `127.0.0.1` para que Docker pueda conectarse a Ollama en tu máquina host.

### Usar otro modelo

```bash
# Edita docker-compose.yml o crea un .env con:
OLLAMA_MODEL=llama2:7b
```

Luego reinicia:

```bash
docker-compose restart web
```

## 🔧 Troubleshooting

### Error: No se puede conectar a Ollama

**Problema**: La app muestra "Error de conexión"

**Soluciones**:

1. Verifica que Ollama esté corriendo en tu host:
   ```bash
   sudo systemctl status ollama
   ```

2. Asegúrate de usar `host.docker.internal` en lugar de `localhost`:
   ```bash
   OLLAMA_HOST=http://host.docker.internal:11434
   ```

3. En Linux, puede que necesites usar la IP del host:
   ```bash
   # Obtener IP del host
   ip addr show docker0 | grep inet
   
   # Usar esa IP en .env
   OLLAMA_HOST=http://172.17.0.1:11434
   ```

### Puerto 3000 ya en uso

```bash
# Cambiar el puerto en docker-compose.yml
ports:
  - "3001:3000"  # Usa 3001 en lugar de 3000
```

### Cambios en el código no se reflejan

```bash
# Los cambios deberían verse automáticamente gracias a los volumes
# Si no, reinicia el contenedor:
docker-compose restart web
```

### Cambios en el Gemfile

```bash
# Reconstruir la imagen
docker-compose up --build
```

### Limpiar todo y empezar de cero

```bash
# Detener y eliminar contenedores, volúmenes e imágenes
docker-compose down -v
docker-compose up --build
```

### Ver qué está pasando dentro del contenedor

```bash
# Entrar al contenedor
docker-compose exec web bash

# Ver procesos
docker-compose exec web ps aux

# Ver logs de Rails
docker-compose exec web tail -f log/development.log
```

## 📦 Estructura de Docker

### Dockerfile

Contiene la definición de la imagen:
- Usa Ruby 3.2.3
- Instala dependencias del sistema
- Instala gemas
- Configura el entorno de desarrollo

### docker-compose.yml

Orquesta los servicios:
- Define el servicio `web` (Rails)
- Mapea el puerto 3000
- Monta volúmenes para desarrollo en vivo
- Configura variables de entorno
- Permite conexión a Ollama en el host

### Volúmenes

- `.:/rails` - Monta el código para desarrollo en vivo
- `bundle_cache` - Cachea las gemas para builds más rápidos

## 🎯 Ventajas de usar Docker

✅ **Sin instalación de Ruby** - Todo corre en el contenedor  
✅ **Entorno consistente** - Misma versión en todos lados  
✅ **Fácil de compartir** - Solo necesitas Docker  
✅ **Desarrollo en vivo** - Los cambios se ven inmediatamente  
✅ **Fácil limpieza** - `docker-compose down -v` elimina todo  

## 🚢 Despliegue en producción

Para producción, considera usar:

- **Docker Hub** o **GitHub Container Registry** para las imágenes
- **Railway**, **Render**, o **Fly.io** para hosting
- Variables de entorno para configuración sensible
- Un Dockerfile optimizado para producción (multi-stage build)

## 📚 Recursos adicionales

- [Documentación de Docker](https://docs.docker.com/)
- [Docker Compose](https://docs.docker.com/compose/)
- [Rails con Docker](https://docs.docker.com/samples/rails/)
- [Ollama](https://ollama.ai/)

## 💡 Tips

1. **Primera ejecución lenta**: Es normal, Docker descarga imágenes e instala gemas
2. **Ejecuciones siguientes**: Mucho más rápidas gracias al caché
3. **Desarrollo activo**: Los cambios en el código se ven sin reiniciar
4. **Cambios en gemas**: Requieren rebuild (`docker-compose up --build`)
5. **Limpieza periódica**: `docker system prune` libera espacio

---

¿Problemas? Abre un issue en GitHub o revisa los logs con `docker-compose logs -f`
