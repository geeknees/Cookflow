# ABOUTME: Tests the OpenAI recipe provider request shape and parsed output.
# ABOUTME: Keeps SDK-backed structured output behavior covered without real API calls.
require "test_helper"

class OpenaiRecipeProviderTest < ActiveSupport::TestCase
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

  test "uses OpenAI structured output for recipe candidates" do
    client = FakeClient.new(parsed: {
      recipes: [
        {
          title: "卵炒め",
          summary: "短時間の炒めもの",
          time_minutes: 15,
          difficulty: "初心者",
          used_ingredients: [ "卵" ],
          missing_ingredients: [ "塩" ],
          ingredients: [ "卵 2個" ],
          steps: [ "卵を焼く" ],
          substitutions: [],
          tips: [ "弱火にする" ],
          warnings: [ "卵は中心まで加熱してください" ]
        }
      ]
    })
    request = RecipeRequest.new(
      ingredients: "卵",
      servings: 2,
      time_limit: "30分以内",
      mood: "ほっとする",
      skill_level: "初心者"
    )

    json = Providers::OpenaiRecipeProvider.new(client: client, model: "gpt-test").generate_recipes(request)

    payload = JSON.parse(json)
    assert_equal "卵炒め", payload.fetch("recipes").first.fetch("title")
    assert_equal "gpt-test", client.requests.first.fetch(:model)
    assert_equal Providers::OpenaiStructuredOutput::RecipeCandidates, client.requests.first.fetch(:text)
  end
end
