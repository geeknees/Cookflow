# ABOUTME: Defines the replaceable HTTP JSON provider interface for real AI calls.
# ABOUTME: Keeps external AI configuration outside controllers and models.
require "net/http"

module Providers
  class HttpJsonRecipeProvider
    def initialize(endpoint: ENV["AI_RECIPE_ENDPOINT"], api_key: ENV["AI_RECIPE_API_KEY"])
      @endpoint = endpoint
      @api_key = api_key
    end

    def generate_recipes(recipe_request)
      raise AiRecipeGenerator::InvalidResponseError, "AI_RECIPE_ENDPOINT is not configured" if endpoint.blank?

      response = Net::HTTP.post(
        URI(endpoint),
        { prompt: prompt_for(recipe_request), response_format: "json" }.to_json,
        headers
      )

      raise AiRecipeGenerator::InvalidResponseError, "AI provider returned HTTP #{response.code}" unless response.is_a?(Net::HTTPSuccess)

      response.body
    end

    private

    attr_reader :endpoint, :api_key

    def headers
      base_headers = { "Content-Type" => "application/json" }
      return base_headers if api_key.blank?

      base_headers.merge("Authorization" => "Bearer #{api_key}")
    end

    def prompt_for(recipe_request)
      <<~PROMPT
        Process Recipeの候補をJSONだけで3件返してください。外部レシピサイトの文章をコピーしないでください。
        栄養や医療上の保証は書かないでください。肉、魚、卵を使う場合は必ず食品安全の警告をwarningsに入れてください。

        必須JSON形式:
        {"recipes":[{"title":"","summary":"","time_minutes":30,"difficulty":"","used_ingredients":[],"missing_ingredients":[],"ingredients":[],"steps":[],"substitutions":[],"tips":[],"warnings":[]}]}

        材料: #{recipe_request.ingredients}
        人数: #{recipe_request.servings}
        時間: #{recipe_request.time_limit}
        気分: #{recipe_request.mood}
        スキル: #{recipe_request.skill_level}
        道具: #{recipe_request.tools.join(", ")}
        避けたい材料: #{recipe_request.avoid_ingredients}
        メモ: #{recipe_request.notes}
      PROMPT
    end
  end
end
