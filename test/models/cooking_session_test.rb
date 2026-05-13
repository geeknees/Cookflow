# ABOUTME: Tests cooking session completion, rating, and memo state.
# ABOUTME: Keeps cooked history behavior covered at the model layer.
require "test_helper"

class CookingSessionTest < ActiveSupport::TestCase
  test "accepts only supported ratings" do
    session = CookingSession.new(rating: "excellent")

    assert_not session.valid?
    assert_includes session.errors[:rating], "is not included in the list"
  end

  test "marking cooked stores rating, memo, and timestamp" do
    session = CookingSession.create!(generated_recipe: generated_recipe)

    session.mark_cooked!(rating: "good", memo: "また作りたい")

    assert_equal "completed", session.status
    assert_equal "good", session.rating
    assert_equal "また作りたい", session.memo
    assert_not_nil session.cooked_at
  end

  private

  def generated_recipe
    request = RecipeRequest.create!(
      ingredients: "豆腐",
      servings: 2,
      time_limit: "30分以内",
      mood: "ほっとする",
      skill_level: "初心者"
    )

    request.generated_recipes.create!(
      candidate_index: 1,
      title: "豆腐炒め",
      summary: "豆腐を軽く炒めます",
      time_minutes: 15,
      difficulty: "初心者",
      used_ingredients: [ "豆腐" ],
      missing_ingredients: [ "塩" ],
      ingredients: [ "豆腐 1丁" ],
      steps: [ "豆腐を炒める" ],
      substitutions: [],
      tips: [],
      warnings: [ "熱いフライパンに注意してください。" ],
      source_payload: {}
    )
  end
end
