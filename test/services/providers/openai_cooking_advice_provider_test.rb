# ABOUTME: Tests the OpenAI cooking advice provider request and parsed advice.
# ABOUTME: Avoids network calls while covering the SDK-backed provider boundary.
require "test_helper"

class OpenaiCookingAdviceProviderTest < ActiveSupport::TestCase
  FakeContent = Struct.new(:parsed, keyword_init: true)
  FakeOutput = Struct.new(:content, keyword_init: true)
  FakeResponse = Struct.new(:output, keyword_init: true)

  class FakeResponses
    def initialize(client)
      @client = client
    end

    def create(**params)
      @client.requests << params
      @client.response
    end
  end

  class FakeClient
    attr_reader :requests, :response

    def initialize(parsed:)
      @requests = []
      @response = FakeResponse.new(output: [ FakeOutput.new(content: [ FakeContent.new(parsed: parsed) ]) ])
    end

    def responses
      FakeResponses.new(self)
    end
  end

  test "uses OpenAI structured output for cooking advice" do
    client = FakeClient.new(parsed: { advice: "火を弱めて少量の水を加えてください。" })
    cooking_session = CookingSession.new(generated_recipe: generated_recipe)

    advice = Providers::OpenaiCookingAdviceProvider.new(client: client, model: "gpt-test").advise(cooking_session, "焦げそうです")

    assert_equal "火を弱めて少量の水を加えてください。", advice
    assert_equal "gpt-test", client.requests.first.fetch(:model)
    assert_equal Providers::OpenaiStructuredOutput::CookingAdvice, client.requests.first.fetch(:text)
  end

  private

  def generated_recipe
    GeneratedRecipe.new(
      title: "卵炒め",
      summary: "卵の料理",
      time_minutes: 15,
      difficulty: "初心者",
      ingredients: [ "卵 2個" ],
      steps: [ "焼く" ],
      warnings: [ "卵は中心まで加熱してください" ]
    )
  end
end
