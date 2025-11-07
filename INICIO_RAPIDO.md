# 🚀 Inicio Rápido con Docker

## ¡Solo 2 pasos!

### 1. Levantar los contenedores

```bash
docker compose up --build
```

**Esto hace TODO automáticamente:**
- ✅ Descarga imágenes de Docker (Ruby + Ollama)
- ✅ Instala dependencias de Rails
- ✅ Inicia Ollama
- ✅ **Descarga el modelo deepseek-r1:1.5b automáticamente** (~1.1 GB)
- ✅ Inicia la aplicación Rails

**Primera vez**: Tardará 2-5 minutos descargando todo.

**Siguientes veces**: Instantáneo (todo está en caché).

### 2. Abrir la aplicación

Cuando veas en los logs:
```
✅ Modelo deepseek-r1:1.5b descargado!
🎉 Ollama listo en http://localhost:11434
```

Visita: **http://localhost:3000**

## Comandos útiles

```bash
# Ver logs
docker compose logs -f

# Ver logs solo de Rails
docker compose logs -f web

# Ver logs solo de Ollama
docker compose logs -f ollama

# Detener todo
docker compose down

# Reiniciar
docker compose restart

# Limpiar todo (incluyendo volúmenes)
docker compose down -v
```

## Verificar que Ollama funciona

```bash
# Listar modelos instalados
docker exec -it ollama ollama list

# Probar el endpoint
curl http://localhost:11434/api/tags
```

## Troubleshooting

### Puerto 11434 ocupado

Si ves el error "address already in use":

```bash
# Detener Ollama local
sudo systemctl stop ollama

# Volver a intentar
docker compose up -d
```

### El modelo no responde

```bash
# Verificar que el modelo está descargado
docker exec -it ollama ollama list

# Si no está, descargarlo
docker exec -it ollama ollama pull deepseek-r1:1.5b
```

### Cambiar de modelo

```bash
# Editar .env o exportar variable
export OLLAMA_MODEL=llama2:7b

# Reiniciar
docker compose restart web
```

## ¡Listo!

La aplicación debería estar funcionando en **http://localhost:3000** 🎉
