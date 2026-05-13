# ABOUTME: Generates recipe candidates with OpenAI Responses API structured output.
# ABOUTME: Uses the official OpenAI Ruby SDK and the server-side OPENAI_API_KEY.
module Providers
  class OpenaiRecipeProvider
    def initialize(client: nil, model: OpenaiStructuredOutput.model)
      @client = client
      @model = model
    end

    def generate_recipes(recipe_request)
      response = client.responses.create(
        model: model,
        input: [
          { role: :system, content: system_prompt },
          { role: :user, content: user_prompt(recipe_request) }
        ],
        reasoning: { effort: "low" },
        text: OpenaiStructuredOutput::RecipeCandidates
      )

      OpenaiStructuredOutput.parsed_response(response).to_json
    rescue OpenAI::Errors::Error => error
      raise AiRecipeGenerator::InvalidResponseError, "OpenAI recipe generation failed: #{error.message}"
    end

    private

    attr_reader :model

    def client
      @client || OpenaiStructuredOutput.client
    end

    def system_prompt
      <<~PROMPT
        あなたはCookflowの料理アシスタントです。ユーザーの手元の材料と制約から、実用的なレシピ候補を3件作ります。
        外部レシピサイトを参照したり、既存レシピ文をコピーしたりしないでください。
        医療、栄養、健康効果の保証は書かないでください。
        肉、魚、卵を使う候補では、中心まで十分に加熱する食品安全の注意をwarningsへ必ず入れてください。
      PROMPT
    end

    def user_prompt(recipe_request)
      <<~PROMPT
        レシピ候補を3件作ってください。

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
