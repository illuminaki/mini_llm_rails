# frozen_string_literal: true

require 'rails_helper'
require 'webmock/rspec'

RSpec.describe 'AI Chat', type: :request do
  let(:ollama_host) { OLLAMA_HOST }
  let(:ollama_model) { OLLAMA_MODEL }

  describe 'GET /' do
    it 'renderiza la página principal' do
      get root_path
      expect(response).to have_http_status(:success)
      expect(response.body).to include('Chat con DeepSeek')
    end
  end

  describe 'POST /ai/chat' do
    let(:prompt) { '¿Qué es Ruby on Rails?' }
    let(:ollama_response) do
      {
        model: ollama_model,
        created_at: '2024-01-01T00:00:00Z',
        message: {
          role: 'assistant',
          content: 'Ruby on Rails es un framework web escrito en Ruby.'
        },
        done: true
      }.to_json
    end

    context 'con un prompt válido' do
      before do
        stub_request(:post, "#{ollama_host}/api/chat")
          .with(
            body: hash_including(
              model: ollama_model,
              messages: [{ role: 'user', content: prompt }],
              stream: false
            )
          )
          .to_return(
            status: 200,
            body: ollama_response,
            headers: { 'Content-Type' => 'application/json' }
          )
      end

      it 'retorna éxito y muestra la respuesta' do
        post ai_chat_path, params: { prompt: prompt }
        
        expect(response).to have_http_status(:success)
        expect(response.body).to include('Ruby on Rails es un framework web')
        expect(response.body).to include(prompt)
      end

      it 'muestra mensaje de éxito' do
        post ai_chat_path, params: { prompt: prompt }
        
        expect(response.body).to include('Respuesta generada exitosamente')
      end
    end

    context 'sin prompt' do
      it 'muestra error de validación' do
        post ai_chat_path, params: { prompt: '' }
        
        expect(response).to have_http_status(:success)
        expect(response.body).to include('Por favor ingresa un prompt')
      end
    end

    context 'cuando Ollama no está disponible' do
      before do
        stub_request(:post, "#{ollama_host}/api/chat")
          .to_raise(Faraday::ConnectionFailed.new('Connection refused'))
      end

      it 'muestra error de conexión' do
        post ai_chat_path, params: { prompt: prompt }
        
        expect(response).to have_http_status(:success)
        expect(response.body).to include('Error de conexión')
        expect(response.body).to include('Verifica que Ollama esté corriendo')
      end

      it 'preserva el prompt ingresado' do
        post ai_chat_path, params: { prompt: prompt }
        
        expect(response.body).to include(prompt)
      end
    end

    context 'cuando hay un timeout' do
      before do
        stub_request(:post, "#{ollama_host}/api/chat")
          .to_raise(Faraday::TimeoutError.new('execution expired'))
      end

      it 'muestra error de timeout' do
        post ai_chat_path, params: { prompt: prompt }
        
        expect(response).to have_http_status(:success)
        expect(response.body).to include('Timeout')
      end
    end

    context 'cuando Ollama retorna un error' do
      before do
        stub_request(:post, "#{ollama_host}/api/chat")
          .to_return(status: 500, body: 'Internal Server Error')
      end

      it 'muestra error de Ollama' do
        post ai_chat_path, params: { prompt: prompt }
        
        expect(response).to have_http_status(:success)
        expect(response.body).to include('Error de Ollama')
      end
    end
  end
end
