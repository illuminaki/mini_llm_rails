# Comandos Útiles - Mini LLM Rails

## 🚀 Iniciar la aplicación

```bash
# Iniciar el servidor Rails
rails s

# O con bin/rails
bin/rails server

# En un puerto específico
rails s -p 3001
```

Luego abre: **http://localhost:3000**

## 🧪 Tests

```bash
# Ejecutar todos los tests
bundle exec rspec

# Con formato detallado
bundle exec rspec --format documentation

# Solo tests del service
bundle exec rspec spec/services/

# Solo tests de requests
bundle exec rspec spec/requests/

# Un archivo específico
bundle exec rspec spec/services/ollama_client_spec.rb
```

## 🔍 Verificar Ollama

```bash
# Ver estado del servicio
sudo systemctl status ollama

# Iniciar Ollama
sudo systemctl start ollama

# Reiniciar Ollama
sudo systemctl restart ollama

# Ver logs en tiempo real
sudo journalctl -u ollama -f

# Probar el endpoint
curl http://127.0.0.1:11434/api/tags

# Listar modelos instalados
ollama list

# Descargar un modelo
ollama pull deepseek-r1:1.5b
```

## ⚙️ Variables de entorno

```bash
# Usar un host diferente
OLLAMA_HOST=http://192.168.1.100:11434 rails s

# Usar otro modelo
OLLAMA_MODEL=llama2:7b rails s

# Combinar ambas
OLLAMA_HOST=http://localhost:11434 OLLAMA_MODEL=mistral:latest rails s
```

## 🛠️ Rails útiles

```bash
# Consola de Rails
rails console
# o
rails c

# Ver rutas
rails routes

# Ver rutas filtradas
rails routes | grep ai

# Limpiar logs
rake log:clear

# Ver versión de Rails
rails --version

# Ver versión de Ruby
ruby --version
```

## 🐛 Debug

```bash
# Ver logs del servidor en tiempo real
tail -f log/development.log

# Limpiar cache
rails tmp:clear

# Reiniciar servidor (Ctrl+C y luego)
rails s
```

## 📦 Dependencias

```bash
# Instalar gemas
bundle install

# Actualizar una gema específica
bundle update faraday

# Ver gemas instaladas
bundle list

# Ver dónde está instalada una gema
bundle show faraday
```

## 🧹 Limpieza

```bash
# Limpiar archivos temporales
rails tmp:clear

# Limpiar logs
rails log:clear

# Limpiar todo
rails tmp:clear log:clear
```

## 🔄 Probar cambios

Después de modificar código:

1. **Modelos/Services**: No necesitas reiniciar en development
2. **Initializers**: Reinicia el servidor (Ctrl+C y `rails s`)
3. **Rutas**: Reinicia el servidor
4. **Vistas**: No necesitas reiniciar, solo refresca el navegador

## 📝 Ejemplos de prompts para probar

```
- Explícame qué es Ruby on Rails
- ¿Cuál es la diferencia entre GET y POST?
- Dame un ejemplo de código Ruby
- ¿Qué es un closure en programación?
- Explica el patrón MVC
```

## 🎨 Personalización rápida

### Cambiar temperatura del modelo

Edita `app/services/ollama_client.rb`:

```ruby
DEFAULT_OPTIONS = {
  temperature: 0.7,  # Cambiar este valor (0.0 - 1.0)
  num_ctx: 8192
}.freeze
```

### Cambiar colores de la UI

Edita `app/views/ai/index.html.erb` en la sección `<style>`.

## 🔗 URLs útiles

- **App local**: http://localhost:3000
- **Health check**: http://localhost:3000/up
- **Ollama API**: http://127.0.0.1:11434/api/tags

## 💡 Tips

1. **Si el modelo tarda mucho**: Usa un modelo más pequeño como `deepseek-r1:1.5b`
2. **Si hay errores de conexión**: Verifica que Ollama esté corriendo
3. **Para ver qué está pasando**: Revisa `log/development.log`
4. **Tests fallan**: Asegúrate de que WebMock esté instalado: `bundle install`
