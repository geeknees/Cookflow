# ABOUTME: Tests generated recipe candidate validation rules and safety helpers.
# ABOUTME: Guards the persisted AI JSON shape used by recipe pages.
require "test_helper"

class GeneratedRecipeTest < ActiveSupport::TestCase
  test "requires the recipe fields shown to users" do
    recipe = GeneratedRecipe.new

    assert_not recipe.valid?
    assert_includes recipe.errors[:title], "can't be blank"
    assert_includes recipe.errors[:summary], "can't be blank"
    assert_includes recipe.errors[:time_minutes], "is not a number"
    assert_includes recipe.errors[:difficulty], "can't be blank"
    assert_includes recipe.errors[:ingredients], "must include at least one item"
    assert_includes recipe.errors[:steps], "must include at least one item"
  end

  test "detects animal protein ingredients that need food safety warnings" do
    recipe = GeneratedRecipe.new(ingredients: [ "卵", "豚肉", "ねぎ" ])

    assert recipe.requires_food_safety_warning?
  end
end
