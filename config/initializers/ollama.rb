# frozen_string_literal: true

# Configuración de Ollama
OLLAMA_HOST  = ENV.fetch("OLLAMA_HOST", "http://127.0.0.1:11434")
OLLAMA_MODEL = ENV.fetch("OLLAMA_MODEL", "deepseek-r1:1.5b")

Rails.logger.info "Ollama configurado: #{OLLAMA_HOST} con modelo #{OLLAMA_MODEL}"
