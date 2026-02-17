# frozen_string_literal: true

module Azure
  class ChatService
    def initialize(
      endpoint: ENV.fetch("AZURE_OPENAI_ENDPOINT"),
      api_key: ENV.fetch("AZURE_OPENAI_API_KEY"),
      deployment: ENV.fetch("AZURE_OPENAI_DEPLOYMENT"),
      api_version: ENV.fetch("AZURE_OPENAI_API_VERSION", "2024-06-01")
    )
      @endpoint = endpoint
      @api_key = api_key
      @deployment = deployment
      @api_version = api_version
    end

    def call(prompt)
      url = "#{@endpoint}/openai/deployments/#{@deployment}/chat/completions?api-version=#{@api_version}"

      conn = Faraday.new do |f|
        f.request :json
        f.response :json, content_type: /\bjson$/
        f.request :retry, max: 2, interval: 0.2, backoff_factor: 2
        f.options.open_timeout = 5
        f.options.timeout = 30
      end

      payload = {
        messages: [
          { role: "system", content: "You are a helpful assistant." },
          { role: "user", content: prompt }
        ],
        max_tokens: 150,
        temperature: 0.7
      }

      resp = conn.post(url) do |req|
        req.headers["api-key"] = @api_key
        req.headers["Content-Type"] = "application/json"
        req.body = payload
      end

      raise "Azure OpenAI error: #{resp.status} - #{resp.body}" unless resp.success?
      resp.body.dig("choices", 0, "message", "content") || "No response from Azure OpenAI."
    end
  end
end
