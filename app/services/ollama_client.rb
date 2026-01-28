# frozen_string_literal: true

require 'faraday'
require 'faraday/retry'

# Client for interacting with Ollama API
class OllamaClient
  class OllamaError < StandardError; end
  class TimeoutError < OllamaError; end
  class ConnectionError < OllamaError; end

  DEFAULT_OPTIONS = {
    temperature: 0.2,
    num_ctx: 8192
  }.freeze

  def initialize(host: OLLAMA_HOST, model: OLLAMA_MODEL)
    @host = host
    @model = model
    @connection = build_connection
  end

  # Envía un chat al modelo de Ollama
  # @param messages [Array<Hash>] Array de mensajes con formato {role: "user", content: "..."}
  # @param stream [Boolean] Si debe hacer streaming (por ahora solo soportamos false)
  # @param options [Hash] Opciones adicionales para el modelo
  # @return [String] El contenido de la respuesta del modelo
  def chat(messages:, stream: false, **options)
    payload = build_payload(messages, stream, options)
    response = perform_request(payload)
    handle_response(response)
  rescue Faraday::TimeoutError, Timeout::Error => e
    raise TimeoutError, "Timeout al conectar con Ollama: #{e.message}"
  rescue Faraday::ConnectionFailed => e
    raise ConnectionError, "No se pudo conectar con Ollama en #{@host}. ¿Está corriendo? Error: #{e.message}"
  rescue StandardError => e
    raise OllamaError, "Error inesperado: #{e.message}"
  end

  private

  def build_payload(messages, stream, options)
    {
      model: @model,
      messages: messages,
      stream: stream,
      options: DEFAULT_OPTIONS.merge(options)
    }
  end

  def perform_request(payload)
    @connection.post('/api/chat') do |req|
      req.headers['Content-Type'] = 'application/json'
      req.body = payload.to_json
    end
  end

  def build_connection
    Faraday.new(url: @host) do |f|
      f.request :retry, retry_options
      f.adapter Faraday.default_adapter
      f.options.timeout = 120
      f.options.open_timeout = 20
    end
  end

  def retry_options
    {
      max: 2,
      interval: 0.5,
      backoff_factor: 2,
      exceptions: [Faraday::TimeoutError]
    }
  end

  def handle_response(response)
    raise OllamaError, "Error HTTP #{response.status}: #{response.body}" unless response.success?

    body = JSON.parse(response.body)

    # La respuesta de /api/chat tiene este formato:
    # {"model":"...","created_at":"...","message":{"role":"assistant","content":"..."},"done":true}
    message = body.dig('message', 'content')

    raise OllamaError, "Respuesta vacía del modelo. Body: #{body.inspect}" if message.nil? || message.empty?

    message
  rescue JSON::ParserError => e
    raise OllamaError, "Error al parsear respuesta JSON: #{e.message}"
  end
end
