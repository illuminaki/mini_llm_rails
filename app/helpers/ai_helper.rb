# frozen_string_literal: true

# Helper for AI-related views
module AiHelper
  def format_chat_timestamp(timestamp)
    return '' if timestamp.blank?

    # Handle both Time objects and string timestamps
    time = timestamp.is_a?(String) ? Time.parse(timestamp) : timestamp
    time.strftime('%H:%M')
  rescue ArgumentError
    timestamp.to_s
  end

  def markdown(text)
    return '' if text.blank?

    # Simple markdown rendering for now, can be expanded with Redcarpet or Kramdown
    simple_format(text)
  end
end
