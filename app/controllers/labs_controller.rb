class LabsController < ApplicationController
  def index
  end

  def chat
    prompt = params[:prompt].to_s.strip
    redirect_to root_path, alert: "Prompt cannot be blank." and return if prompt.blank?

    @response = chat_service(prompt)
    render :index
  rescue => e
    redirect_to root_path, alert: "Error processing chat request: #{e.message}"
  end

  def tts
    text = params[:text].to_s.strip
    redirect_to root_path, alert: "Text cannot be blank." and return if text.blank?

    audio_data = tts_service(text)
    send_data audio_data, filename: "response.wav", type: "audio/wav"
  rescue => e
    redirect_to root_path, alert: "Error processing TTS request: #{e.message}"
  end

  private

  def chat_service(prompt)
    Azure::ChatService.new.call(prompt)
  end

  def tts_service(text)
    Azure::TextToSpeechService.new.call(text)
  end
end
