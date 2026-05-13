# ABOUTME: Provides deterministic cooking adjustment advice in development and test.
# ABOUTME: Keeps cooking chat usable without external AI provider calls.
module Providers
  class MockCookingAdviceProvider
    def advise(cooking_session, question)
      recipe = cooking_session.generated_recipe

      [
        "「#{recipe.title}」の途中調整です。",
        practical_tip_for(question),
        "肉・魚・卵を使っている場合は中心まで十分に加熱してください。"
      ].join(" ")
    end

    private

    def practical_tip_for(question)
      return "焦げそうなら火を弱め、鍋肌に少量の水を入れて温度を下げてください。" if question.include?("焦")
      return "味が薄い場合は塩分を少しずつ足し、入れるたびに混ぜて確認してください。" if question.include?("薄")

      "いまの状態を一度止めて確認し、弱火で少しずつ調整してください。"
    end
  end
end
