# Mini LLM Rails

Aplicación Rails simple para consumir la API local de Ollama/DeepSeek con una interfaz de chat interactiva que **no recarga la página** usando Hotwire/Turbo.

## Requisitos

- **Ruby**: 3.2.3 (gestionado con RVM)
- **Rails**: 7.1.3
- **Ollama**: Instalado y corriendo localmente
- **Modelo DeepSeek**: `deepseek-r1:1.5b` (o el modelo que prefieras)

## Instalación

### Opción A: Con Docker (Recomendado - Sin instalar Ruby ni Ollama)

**Todo automático!** Solo necesitas Docker instalado:

```bash
# 1. Clonar el repositorio
git clone https://github.com/illuminaki/mini_llm_rails.git
cd mini_llm_rails

# 2. Levantar con Docker (descarga modelo automáticamente)
docker compose up --build

# 3. Esperar a que se descargue el modelo (primera vez: ~2-5 minutos)
# Verás: "Descargando modelo deepseek-r1:1.5b..."

# 4. Cuando veas "Modelo descargado!" abrir http://localhost:3000
```

**Nota**: La primera vez tardará en descargar:
- Imágenes de Docker (Ruby + Ollama)
- Modelo de IA (~1.1 GB)

Las siguientes veces será instantáneo.

**Guía completa de Docker**: Ver [DOCKER.md](DOCKER.md)

### Opción B: Instalación local (Con Ruby/RVM)

### 1. Verificar que Ollama esté corriendo

```bash
# Verificar el estado del servicio
sudo systemctl status ollama

# Si no está corriendo, iniciarlo
sudo systemctl start ollama

# Verificar que el endpoint responde
curl http://127.0.0.1:11434/api/tags
```

### 2. Descargar el modelo (si no lo tienes)

```bash
ollama pull deepseek-r1:1.5b
```

### 3. Clonar e instalar dependencias

```bash
cd mini_llm_rails
bundle install
```

### 4. Ejecutar tests (opcional pero recomendado)

```bash
bundle exec rspec
```

## Uso

### Iniciar el servidor

```bash
bin/rails server
# o simplemente
rails s
```

### Abrir en el navegador

Visita: **http://localhost:3000**

### Probar un prompt

1. Escribe tu pregunta en el textarea
2. Haz clic en "Enviar"
3. La respuesta aparece **sin recargar la página**
4. El historial se mantiene durante tu sesión
5. Puedes limpiar el historial con el botón "Limpiar historial"

### Características del chat

- **Sin recarga de página**: Usa Hotwire/Turbo para actualizaciones instantáneas.
- **Persistencia en Base de Datos**: Historial guardado en SQLite (sin límite de cookies).
- **Auto-scroll Inteligente**: El chat siempre muestra el último mensaje.
- **Preloader "Thinking..."**: Feedback visual inmediato con animación.
- **Validaciones de Seguridad**: Protección contra inyección y límites de contenido.
- **Timestamps**: Cada mensaje muestra la hora.
- **Interfaz Moderna**: Tema oscuro con glassmorphism e iconos profesionales.

## Configuración

La aplicación usa variables de entorno para configurar Ollama:

### Variables disponibles

| Variable | Default | Descripción |
|----------|---------|-------------|
| `OLLAMA_HOST` | `http://127.0.0.1:11434` | URL del servidor Ollama |
| `OLLAMA_MODEL` | `deepseek-r1:1.5b` | Modelo a utilizar |

### Ejemplo de uso

```bash
# Usar un host diferente
OLLAMA_HOST=http://192.168.1.100:11434 rails s

# Usar otro modelo
OLLAMA_MODEL=llama2:7b rails s

# Combinar ambas
OLLAMA_HOST=http://localhost:11434 OLLAMA_MODEL=mistral:latest rails s
```

### Archivo .env (opcional)

Puedes crear un archivo `.env` en la raíz del proyecto:

```bash
OLLAMA_HOST=http://127.0.0.1:11434
OLLAMA_MODEL=deepseek-r1:1.5b
```

Y usar la gema `dotenv-rails` para cargarlo automáticamente.

## Tests

La aplicación incluye tests con RSpec, WebMock y Faraday:

```bash
# Ejecutar todos los tests
bundle exec rspec

# Ejecutar solo tests del service
bundle exec rspec spec/services

# Ejecutar solo tests de requests
bundle exec rspec spec/requests

# Con detalles
bundle exec rspec --format documentation
```

## Troubleshooting

### El servidor no responde

**Problema**: La app muestra "Error de conexión"

**Soluciones**:
```bash
# 1. Verificar que Ollama esté corriendo
sudo systemctl status ollama

# 2. Reiniciar Ollama si es necesario
sudo systemctl restart ollama

# 3. Verificar el puerto
curl http://127.0.0.1:11434/api/tags

# 4. Ver logs de Ollama
sudo journalctl -u ollama -f
```

### El modelo no está disponible

**Problema**: Error indicando que el modelo no existe

**Solución**:
```bash
# Listar modelos instalados
ollama list

# Descargar el modelo necesario
ollama pull deepseek-r1:1.5b

# O usar otro modelo que ya tengas
OLLAMA_MODEL=llama2:7b rails s
```

### Puerto 11434 ocupado

**Problema**: Ollama usa otro puerto

**Solución**:
```bash
# Verificar en qué puerto está Ollama
sudo netstat -tlnp | grep ollama

# Configurar la variable de entorno
OLLAMA_HOST=http://127.0.0.1:PUERTO_CORRECTO rails s
```

### Timeout en las respuestas

**Problema**: El modelo tarda mucho en responder

**Soluciones**:
- Usar un modelo más pequeño (ej: `deepseek-r1:1.5b` en lugar de versiones más grandes)
- Aumentar el timeout en `app/services/ollama_client.rb` (línea 64-65)
- Verificar recursos del sistema (RAM, CPU)

### Tests fallan

**Problema**: Los tests no pasan

**Soluciones**:
```bash
# Asegurarse de que las gemas de test están instaladas
bundle install

# Verificar que WebMock esté configurado
bundle exec rspec spec/services/ollama_client_spec.rb -fd
```

## Estructura del proyecto

```
mini_llm_rails/
├── app/
│   ├── controllers/
│   │   └── ai_controller.rb          # Controlador principal
│   ├── services/
│   │   └── ollama_client.rb          # Cliente HTTP para Ollama
│   └── views/
│       └── ai/
│           └── index.html.erb        # Vista del chat
├── config/
│   ├── initializers/
│   │   └── ollama.rb                 # Configuración de Ollama
│   └── routes.rb                     # Rutas de la app
├── spec/
│   ├── requests/
│   │   └── ai_requests_spec.rb       # Tests de integración
│   └── services/
│       └── ollama_client_spec.rb     # Tests del service
└── README.md
```

## Cambiar de /api/chat a /api/generate

Si prefieres usar el endpoint de "completion" en lugar de "chat":

1. Edita `app/services/ollama_client.rb`
2. Cambia la línea 36 de `/api/chat` a `/api/generate`
3. Ajusta el payload para usar `prompt` en lugar de `messages`:

```ruby
payload = {
  model: @model,
  prompt: messages.first[:content],  # Tomar solo el contenido
  stream: stream,
  options: DEFAULT_OPTIONS.merge(options)
}
```

4. Ajusta el parseo de la respuesta (línea 77):

```ruby
# Para /api/generate la respuesta es:
# {"model":"...","created_at":"...","response":"...","done":true}
response_text = body['response']
```

## Personalización

### Cambiar parámetros del modelo

Edita `app/services/ollama_client.rb`, línea 11-14:

```ruby
DEFAULT_OPTIONS = {
  temperature: 0.7,      # Más creativo (0.0 - 1.0)
  num_ctx: 4096,         # Contexto más corto
  top_p: 0.9,            # Nucleus sampling
  top_k: 40              # Top-k sampling
}.freeze
```

## Recursos adicionales

- [Documentación de Ollama](https://github.com/ollama/ollama/blob/main/docs/api.md)
- [Modelos disponibles](https://ollama.ai/library)
- [Rails Guides](https://guides.rubyonrails.org/)
- [Faraday Documentation](https://lostisland.github.io/faraday/)


## Licencia

Este proyecto es de código abierto y está disponible bajo la licencia MIT.
