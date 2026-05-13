# ABOUTME: Defines the replaceable HTTP provider interface for cooking advice.
# ABOUTME: Sends recipe context and a user question to an external AI endpoint.
require "net/http"

module Providers
  class HttpJsonCookingAdviceProvider
    def initialize(endpoint: ENV["AI_COOKING_ADVICE_ENDPOINT"], api_key: ENV["AI_RECIPE_API_KEY"])
      @endpoint = endpoint
      @api_key = api_key
    end

    def advise(cooking_session, question)
      raise AiRecipeGenerator::InvalidResponseError, "AI_COOKING_ADVICE_ENDPOINT is not configured" if endpoint.blank?

      response = Net::HTTP.post(
        URI(endpoint),
        { prompt: prompt_for(cooking_session, question), response_format: "json" }.to_json,
        headers
      )

      raise AiRecipeGenerator::InvalidResponseError, "AI provider returned HTTP #{response.code}" unless response.is_a?(Net::HTTPSuccess)

      parsed = JSON.parse(response.body)
      parsed.fetch("advice")
    rescue JSON::ParserError, KeyError
      raise AiRecipeGenerator::InvalidResponseError, "AI cooking advice response must include advice JSON"
    end

    private

    attr_reader :endpoint, :api_key

    def headers
      base_headers = { "Content-Type" => "application/json" }
      return base_headers if api_key.blank?

      base_headers.merge("Authorization" => "Bearer #{api_key}")
    end

    def prompt_for(cooking_session, question)
      recipe = cooking_session.generated_recipe

      <<~PROMPT
        調理中の質問に、実用的で短い調整アドバイスをJSONだけで返してください。
        医療や栄養の保証は書かないでください。肉、魚、卵が関係する場合は食品安全の注意を含めてください。
        形式: {"advice":""}

        レシピ名: #{recipe.title}
        材料: #{recipe.ingredients.join(", ")}
        手順: #{recipe.steps.join(" / ")}
        注意: #{recipe.warnings.join(" / ")}
        質問: #{question}
      PROMPT
    end
  end
end
