# ABOUTME: Tests the user cooking brief model validations and associations.
# ABOUTME: Keeps request input rules explicit for recipe generation.
require "test_helper"

class RecipeRequestTest < ActiveSupport::TestCase
  test "validates required cooking brief fields" do
    request = RecipeRequest.new

    assert_not request.valid?
    assert_includes request.errors[:ingredients], "can't be blank"
    assert_includes request.errors[:servings], "is not a number"
    assert_includes request.errors[:time_limit], "can't be blank"
    assert_includes request.errors[:mood], "can't be blank"
    assert_includes request.errors[:skill_level], "can't be blank"
  end

  test "normalizes tools to an array without blank values" do
    request = RecipeRequest.new(
      ingredients: "卵、玉ねぎ",
      servings: 2,
      time_limit: "30分以内",
      mood: "やさしい",
      skill_level: "初心者",
      tools: [ "フライパン", "", "電子レンジ" ]
    )

    assert request.valid?
    assert_equal [ "フライパン", "電子レンジ" ], request.tools
  end
end
