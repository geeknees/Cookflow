# ABOUTME: Provides deterministic development and test recipe JSON.
# ABOUTME: Lets the MVP flow run without external recipe scraping or AI calls.
module Providers
  class MockRecipeProvider
    def generate_recipes(recipe_request)
      base_ingredients = split_ingredients(recipe_request.ingredients)
      first_ingredient = base_ingredients.first || "手元の材料"

      {
        recipes: [
          recipe(
            title: "#{first_ingredient}のやさしい炒めもの",
            summary: "手元の材料を短時間でまとめる、失敗しにくい一皿です。",
            time_minutes: 20,
            difficulty: recipe_request.skill_level,
            used_ingredients: base_ingredients.first(3),
            missing_ingredients: [ "塩", "油" ]
          ),
          recipe(
            title: "あるもので作る小鍋風",
            summary: "具材を順番に温めて、味を見ながら調整できる温かい料理です。",
            time_minutes: 30,
            difficulty: "初心者",
            used_ingredients: base_ingredients.first(4),
            missing_ingredients: [ "だし", "醤油" ]
          ),
          recipe(
            title: "気分に合わせた混ぜごはん",
            summary: "主食と具材を合わせて、軽く整えるだけの満足感ある候補です。",
            time_minutes: 25,
            difficulty: "ふつう",
            used_ingredients: base_ingredients,
            missing_ingredients: [ "ごま", "海苔" ]
          )
        ]
      }.to_json
    end

    private

    def recipe(title:, summary:, time_minutes:, difficulty:, used_ingredients:, missing_ingredients:)
      {
        title: title,
        summary: summary,
        time_minutes: time_minutes,
        difficulty: difficulty,
        used_ingredients: used_ingredients,
        missing_ingredients: missing_ingredients,
        ingredients: ingredient_lines(used_ingredients, missing_ingredients),
        steps: [
          "材料を食べやすい大きさにそろえます。",
          "火の通りにくい材料から加熱します。",
          "味を見ながら少しずつ調味します。",
          "全体が温まり、必要な食材に十分火が通ったら盛り付けます。"
        ],
        substitutions: [
          "塩は醤油や味噌で置き換えられます。",
          "油はバターやごま油でも雰囲気を変えられます。"
        ],
        tips: [
          "焦げそうなときは火を弱めて、少量の水を加えてください。",
          "味付けは最後に足すほうが調整しやすいです。"
        ],
        warnings: food_safety_warnings(used_ingredients)
      }
    end

    def ingredient_lines(used_ingredients, missing_ingredients)
      used_ingredients.map { |ingredient| "#{ingredient} 適量" } + missing_ingredients.map { |ingredient| "#{ingredient} 少々" }
    end

    def food_safety_warnings(used_ingredients)
      text = used_ingredients.join(" ")
      return [ "肉・魚・卵を使う場合は中心まで十分に加熱し、調理後は早めに食べてください。" ] if GeneratedRecipe::ANIMAL_PROTEIN_TERMS.any? { |term| text.include?(term) }

      [ "熱い鍋や油でやけどしないように注意してください。" ]
    end

    def split_ingredients(ingredients)
      ingredients.to_s.split(/[、,\n]/).map(&:strip).reject(&:blank?)
    end
  end
end
