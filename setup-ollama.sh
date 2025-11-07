#!/bin/bash
set -e

echo "🚀 Configurando Ollama..."

# Esperar a que Ollama esté listo
echo "⏳ Esperando a que Ollama inicie..."
until curl -s http://localhost:11434/api/tags > /dev/null 2>&1; do
  sleep 2
done

echo "✅ Ollama está listo!"

# Descargar el modelo si no existe
MODEL=${OLLAMA_MODEL:-deepseek-r1:1.5b}
echo "📦 Verificando modelo: $MODEL"

if docker exec ollama ollama list | grep -q "$MODEL"; then
  echo "✅ El modelo $MODEL ya está descargado"
else
  echo "⬇️  Descargando modelo $MODEL (esto puede tardar varios minutos)..."
  docker exec ollama ollama pull "$MODEL"
  echo "✅ Modelo $MODEL descargado exitosamente!"
fi

echo "🎉 ¡Todo listo! La aplicación está corriendo en http://localhost:3000"
