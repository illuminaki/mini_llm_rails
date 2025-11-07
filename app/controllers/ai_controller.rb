# frozen_string_literal: true

class AiController < ApplicationController
  def index
    # Inicializar historial en sesión si no existe
    session[:chat_history] ||= []
    @chat_history = session[:chat_history]
  end

  def chat
    prompt = params[:prompt]

    # Inicializar historial
    session[:chat_history] ||= []

    if prompt.blank?
      @error = "Por favor ingresa un prompt"
      render turbo_stream: turbo_stream.replace(
        "flash-messages",
        partial: "ai/flash",
        locals: { error: @error }
      )
      return
    end

    begin
      client = OllamaClient.new
      messages = [{ role: "user", content: prompt }]
      
      response = client.chat(messages: messages, stream: false)
      
      # Agregar al historial (usar string para timestamp para serialización)
      session[:chat_history] << {
        'prompt' => prompt,
        'response' => response,
        'timestamp' => Time.current.strftime("%H:%M:%S")
      }
      
      @chat_history = session[:chat_history]
      
      # Renderizar con Turbo Stream
      render turbo_stream: [
        turbo_stream.replace("chat-history", partial: "ai/chat_history", locals: { chat_history: @chat_history }),
        turbo_stream.replace("chat-form", partial: "ai/form"),
        turbo_stream.replace("flash-messages", partial: "ai/flash", locals: { success: "Respuesta generada" })
      ]
    rescue OllamaClient::ConnectionError => e
      @error = "Error de conexión: #{e.message}. Verifica que Ollama esté corriendo."
      render turbo_stream: turbo_stream.replace(
        "flash-messages",
        partial: "ai/flash",
        locals: { error: @error }
      )
    rescue OllamaClient::TimeoutError => e
      @error = "Timeout: #{e.message}. El modelo puede estar tardando mucho."
      render turbo_stream: turbo_stream.replace(
        "flash-messages",
        partial: "ai/flash",
        locals: { error: @error }
      )
    rescue OllamaClient::OllamaError => e
      @error = "Error de Ollama: #{e.message}"
      render turbo_stream: turbo_stream.replace(
        "flash-messages",
        partial: "ai/flash",
        locals: { error: @error }
      )
    rescue StandardError => e
      @error = "Error inesperado: #{e.message}"
      Rails.logger.error "Error en chat: #{e.class} - #{e.message}\n#{e.backtrace.join("\n")}"
      render turbo_stream: turbo_stream.replace(
        "flash-messages",
        partial: "ai/flash",
        locals: { error: @error }
      )
    end
  end

  def clear_history
    session[:chat_history] = []
    redirect_to root_path, notice: "Historial limpiado"
  end
end
