# ABOUTME: Tests AI recipe provider parsing and schema validation.
# ABOUTME: Prevents invalid AI JSON from being persisted as recipe candidates.
require "test_helper"

class AiRecipeGeneratorTest < ActiveSupport::TestCase
  class StaticProvider
    def initialize(response)
      @response = response
    end

    def generate_recipes(_recipe_request)
      @response
    end
  end

  test "parses valid provider JSON into exactly three normalized candidates" do
    response = {
      recipes: 3.times.map do |index|
        {
          title: "候補#{index + 1}",
          summary: "短い説明",
          time_minutes: 20,
          difficulty: "初心者",
          used_ingredients: [ "卵" ],
          missing_ingredients: [ "塩" ],
          ingredients: [ "卵 2個", "塩 少々" ],
          steps: [ "卵を溶く", "火を通す" ],
          substitutions: [ "塩は醤油でも可" ],
          tips: [ "弱火で進める" ],
          warnings: [ "卵は中心まで加熱してください" ]
        }
      end
    }.to_json

    request = RecipeRequest.new(
      ingredients: "卵",
      servings: 2,
      time_limit: "30分以内",
      mood: "軽め",
      skill_level: "初心者"
    )

    candidates = AiRecipeGenerator.new(provider: StaticProvider.new(response)).generate(request)

    assert_equal 3, candidates.size
    assert_equal "候補1", candidates.first.fetch(:title)
    assert_equal [ "卵" ], candidates.first.fetch(:used_ingredients)
  end

  test "rejects malformed JSON" do
    request = RecipeRequest.new
    generator = AiRecipeGenerator.new(provider: StaticProvider.new("not-json"))

    error = assert_raises(AiRecipeGenerator::InvalidResponseError) do
      generator.generate(request)
    end

    assert_match "valid JSON", error.message
  end

  test "rejects recipes without food safety warnings when egg meat or fish is used" do
    invalid_recipe = {
      title: "卵炒め",
      summary: "卵の料理",
      time_minutes: 10,
      difficulty: "初心者",
      used_ingredients: [ "卵" ],
      missing_ingredients: [],
      ingredients: [ "卵 2個" ],
      steps: [ "焼く" ],
      substitutions: [],
      tips: [],
      warnings: []
    }
    response = {
      recipes: [ invalid_recipe, invalid_recipe, invalid_recipe ]
    }.to_json

    request = RecipeRequest.new
    generator = AiRecipeGenerator.new(provider: StaticProvider.new(response))

    error = assert_raises(AiRecipeGenerator::InvalidResponseError) do
      generator.generate(request)
    end

    assert_match "food safety warning", error.message
  end
end
