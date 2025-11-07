# frozen_string_literal: true

require 'rails_helper'
require 'webmock/rspec'

RSpec.describe OllamaClient do
  let(:host) { 'http://localhost:11434' }
  let(:model) { 'deepseek-r1:1.5b' }
  let(:client) { described_class.new(host: host, model: model) }
  let(:messages) { [{ role: 'user', content: 'Hola' }] }

  describe '#chat' do
    context 'cuando la respuesta es exitosa' do
      let(:response_body) do
        {
          model: model,
          created_at: '2024-01-01T00:00:00Z',
          message: {
            role: 'assistant',
            content: 'Hola, ¿cómo estás?'
          },
          done: true
        }.to_json
      end

      before do
        stub_request(:post, "#{host}/api/chat")
          .with(
            body: hash_including(
              model: model,
              messages: messages,
              stream: false
            )
          )
          .to_return(
            status: 200,
            body: response_body,
            headers: { 'Content-Type' => 'application/json' }
          )
      end

      it 'retorna el contenido del mensaje' do
        response = client.chat(messages: messages, stream: false)
        expect(response).to eq('Hola, ¿cómo estás?')
      end

      it 'incluye las opciones por defecto en el request' do
        client.chat(messages: messages, stream: false)
        
        expect(WebMock).to have_requested(:post, "#{host}/api/chat").with { |req|
          body = JSON.parse(req.body)
          body['options']['temperature'] == 0.2 &&
          body['options']['num_ctx'] == 8192
        }
      end
    end

    context 'cuando hay un error de conexión' do
      before do
        stub_request(:post, "#{host}/api/chat")
          .to_raise(Faraday::ConnectionFailed.new('Connection refused'))
      end

      it 'lanza ConnectionError con mensaje descriptivo' do
        expect {
          client.chat(messages: messages, stream: false)
        }.to raise_error(OllamaClient::ConnectionError, /No se pudo conectar/)
      end
    end

    context 'cuando hay un timeout' do
      before do
        stub_request(:post, "#{host}/api/chat")
          .to_raise(Faraday::TimeoutError.new('execution expired'))
      end

      it 'lanza TimeoutError' do
        expect {
          client.chat(messages: messages, stream: false)
        }.to raise_error(OllamaClient::TimeoutError, /Timeout/)
      end
    end

    context 'cuando el servidor retorna un error HTTP' do
      before do
        stub_request(:post, "#{host}/api/chat")
          .to_return(status: 500, body: 'Internal Server Error')
      end

      it 'lanza OllamaError con el código de estado' do
        expect {
          client.chat(messages: messages, stream: false)
        }.to raise_error(OllamaClient::OllamaError, /Error HTTP 500/)
      end
    end

    context 'cuando la respuesta no tiene contenido' do
      let(:response_body) do
        {
          model: model,
          created_at: '2024-01-01T00:00:00Z',
          message: {
            role: 'assistant',
            content: ''
          },
          done: true
        }.to_json
      end

      before do
        stub_request(:post, "#{host}/api/chat")
          .to_return(
            status: 200,
            body: response_body,
            headers: { 'Content-Type' => 'application/json' }
          )
      end

      it 'lanza OllamaError indicando respuesta vacía' do
        expect {
          client.chat(messages: messages, stream: false)
        }.to raise_error(OllamaClient::OllamaError, /Respuesta vacía/)
      end
    end

    context 'cuando la respuesta no es JSON válido' do
      before do
        stub_request(:post, "#{host}/api/chat")
          .to_return(
            status: 200,
            body: 'not json',
            headers: { 'Content-Type' => 'application/json' }
          )
      end

      it 'lanza OllamaError indicando error de parseo' do
        expect {
          client.chat(messages: messages, stream: false)
        }.to raise_error(OllamaClient::OllamaError, /Error al parsear/)
      end
    end

    context 'con opciones personalizadas' do
      let(:response_body) do
        {
          model: model,
          created_at: '2024-01-01T00:00:00Z',
          message: {
            role: 'assistant',
            content: 'Respuesta personalizada'
          },
          done: true
        }.to_json
      end

      before do
        stub_request(:post, "#{host}/api/chat")
          .to_return(
            status: 200,
            body: response_body,
            headers: { 'Content-Type' => 'application/json' }
          )
      end

      it 'merge las opciones personalizadas con las por defecto' do
        client.chat(messages: messages, stream: false, temperature: 0.8, top_p: 0.9)
        
        expect(WebMock).to have_requested(:post, "#{host}/api/chat").with { |req|
          body = JSON.parse(req.body)
          body['options']['temperature'] == 0.8 &&
          body['options']['top_p'] == 0.9 &&
          body['options']['num_ctx'] == 8192
        }
      end
    end
  end
end
