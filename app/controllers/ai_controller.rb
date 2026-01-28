# frozen_string_literal: true

# Controller for AI chat interactions
class AiController < ApplicationController
  def index
    @messages = Message.all
  end

  def chat
    result = chat_service.call

    if result.success?
      @messages = Message.all
      respond_to do |format|
        format.turbo_stream { render_success_stream }
        format.html { redirect_to root_path }
      end
    else
      respond_to do |format|
        format.turbo_stream { render_error_stream(result.error) }
        format.html { redirect_to root_path, alert: result.error }
      end
    end
  end

  private

  def chat_service
    ChatService.new(prompt: params[:prompt])
  end

  def render_success_stream
    if Message.count <= 2
      # First interaction: Update the whole container to remove the "Hello" message
      render turbo_stream: [
        turbo_stream.update('chat-history', partial: 'ai/chat_history', locals: { messages: @messages }),
        turbo_stream.replace('chat-form', partial: 'ai/form'),
        turbo_stream.replace('flash-messages', partial: 'ai/flash', locals: { success: 'Respuesta generada' })
      ]
    else
      # Subsequent interactions: Append only the new messages (User + Assistant)
      new_messages = Message.last(2)
      render turbo_stream: [
        turbo_stream.append('chat-history', partial: 'ai/message', collection: new_messages),
        turbo_stream.replace('chat-form', partial: 'ai/form'),
        turbo_stream.replace('flash-messages', partial: 'ai/flash', locals: { success: 'Respuesta generada' })
      ]
    end
  end

  def render_error_stream(error)
    render turbo_stream: turbo_stream.replace(
      'flash-messages',
      partial: 'ai/flash',
      locals: { error: error }
    )
  end

  def clear_history
    Message.delete_all
    redirect_to root_path, notice: 'Historial limpiado'
  end
end
