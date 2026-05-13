# ABOUTME: Generates cooking adjustment advice with OpenAI structured output.
# ABOUTME: Sends the selected recipe and current user question to the official SDK.
module Providers
  class OpenaiCookingAdviceProvider
    def initialize(client: nil, model: OpenaiStructuredOutput.model)
      @client = client
      @model = model
    end

    def advise(cooking_session, question)
      response = client.responses.create(
        model: model,
        input: [
          { role: :system, content: system_prompt },
          { role: :user, content: user_prompt(cooking_session, question) }
        ],
        reasoning: { effort: "low" },
        text: OpenaiStructuredOutput::CookingAdvice
      )

      OpenaiStructuredOutput.parsed_response(response).fetch(:advice)
    rescue OpenAI::Errors::Error => error
      raise AiRecipeGenerator::InvalidResponseError, "OpenAI cooking advice failed: #{error.message}"
    end

    private

    attr_reader :model

    def client
      @client || OpenaiStructuredOutput.client
    end

    def system_prompt
      <<~PROMPT
        あなたはCookflowの調理中アシスタントです。ユーザーの状態に合わせて、短く実用的な調整助言を返します。
        医療、栄養、健康効果の保証は書かないでください。
        肉、魚、卵が関係する場合は食品安全の注意を含めてください。
      PROMPT
    end

    def user_prompt(cooking_session, question)
      recipe = cooking_session.generated_recipe

      <<~PROMPT
        レシピ名: #{recipe.title}
        材料: #{recipe.ingredients.join(", ")}
        手順: #{recipe.steps.join(" / ")}
        注意: #{recipe.warnings.join(" / ")}
        質問: #{question}
      PROMPT
    end
  end
end
