# frozen_string_literal: true

# Service to handle chat interactions with the AI model
class ChatService
  Result = Struct.new(:success?, :response, :error, keyword_init: true)

  def initialize(prompt:)
    @prompt = prompt
    @client = OllamaClient.new
  end

  def call
    return Result.new(success?: false, error: 'Por favor ingresa un prompt') if @prompt.blank?

    perform_chat
  rescue StandardError => e
    handle_error(e)
  end

  private

  def perform_chat
    response = @client.chat(messages: [{ role: 'user', content: @prompt }], stream: false)
    update_history(response)
    Result.new(success?: true, response: response)
  end

  def update_history(response)
    Message.create!(role: 'user', content: @prompt)
    Message.create!(role: 'assistant', content: response)
  end

  def handle_error(error) # rubocop:disable Metrics/MethodLength
    case error
    when OllamaClient::ConnectionError
      Result.new(success?: false, error: "Error de conexión: #{error.message}. Verifica que Ollama esté corriendo.")
    when OllamaClient::TimeoutError
      Result.new(success?: false, error: "Timeout: #{error.message}. El modelo puede estar tardando mucho.")
    when OllamaClient::OllamaError
      Result.new(success?: false, error: "Error de Ollama: #{error.message}")
    else
      Rails.logger.error("ChatService Error: #{error.message}\n#{error.backtrace.join("\n")}")
      Result.new(success?: false, error: "Error inesperado: #{error.message}")
    end
  end
end
