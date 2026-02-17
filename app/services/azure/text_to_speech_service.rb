# frozen_string_literal: true

module Azure
  class TextToSpeechService
    TOKEN_URL_TEMPLATE = "https://%{region}.api.cognitive.microsoft.com/sts/v1.0/issueToken"
    TTS_URL_TEMPLATE   = "https://%{region}.tts.speech.microsoft.com/cognitiveservices/v1"

    def initialize(
      api_key: ENV.fetch("AZURE_SPEECH_KEY"),
      region: ENV.fetch("AZURE_SPEECH_REGION"),
      voice: ENV.fetch("AZURE_SPEECH_VOICE", "en-US-JennyNeural")
    )
      @api_key = api_key
      @region = region
      @voice = voice
    end

    def call(text)
      token = fetch_token

      ssml = <<~SSML
        <speak version='1.0' xml:lang='en-US'>
          <voice xml:lang='en-US' name='#{@voice}'>#{ERB::Util.html_escape(text)}</voice>
        </speak>
      SSML

      tts_url = format(TTS_URL_TEMPLATE, region: @region)
      resp = Faraday.post(tts_url) do |req|
        req.headers["Authorization"] = "Bearer #{token}"
        req.headers["Content-Type"]  = "application/ssml+xml"
        req.headers["X-Microsoft-OutputFormat"] = "riff-16khz-16bit-mono-pcm"
        req.headers["User-Agent"] = "rails-azure-lab"
        req.body = ssml
      end

      raise "Azure Speech TTS error: #{resp.status} - #{resp.body}" unless resp.success?
      resp.body
    end

    private

    def fetch_token
      token_url = format(TOKEN_URL_TEMPLATE, region: @region)
      resp = Faraday.post(token_url) do |req|
        req.headers["Ocp-Apim-Subscription-Key"] = @api_key
        req.headers["Content-Length"] = "0"
      end

      raise "Azure Speech token error: #{resp.status} - #{resp.body}" unless resp.success?
      resp.body
    end
  end
end
