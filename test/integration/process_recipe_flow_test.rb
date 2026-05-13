# ABOUTME: Exercises the main Process Recipe request, cooking, and history flow.
# ABOUTME: Covers the Rails routes and HTML pages used by MVP users.
require "test_helper"

class ProcessRecipeFlowTest < ActionDispatch::IntegrationTest
  test "user generates candidates chooses one cooks and sees history" do
    get root_path
    assert_response :success
    assert_select "h1", "Process Recipe"
    assert_select "textarea[name='recipe_request[ingredients]']"

    post recipe_requests_path, params: {
      recipe_request: {
        ingredients: "卵、玉ねぎ、米",
        servings: 2,
        time_limit: "30分以内",
        mood: "ほっとする",
        skill_level: "初心者",
        tools: [ "フライパン", "電子レンジ" ],
        avoid_ingredients: "牛乳",
        notes: "洗い物を少なく"
      }
    }

    assert_redirected_to recipe_request_path(RecipeRequest.last)
    follow_redirect!
    assert_response :success
    assert_select ".recipe-card", 3
    assert_select "form button", "これを作る"

    recipe = GeneratedRecipe.first
    get generated_recipe_path(recipe)
    assert_response :success
    assert_select "h1", recipe.title
    assert_select "form button", "調理を開始する"
    assert_select "form button", "保存"

    post generated_recipe_cooking_sessions_path(recipe)
    assert_redirected_to cooking_session_path(CookingSession.last)
    follow_redirect!
    assert_response :success
    assert_select "h1", "調理中"

    post cooking_session_cooking_messages_path(CookingSession.last), params: {
      cooking_message: {
        content: "玉ねぎが焦げそうです。どうしたらいい？"
      }
    }

    follow_redirect!
    assert_select ".message.user", text: /玉ねぎが焦げそう/
    assert_select ".message.assistant"

    patch cooking_session_completion_path(CookingSession.last), params: {
      cooking_session: {
        rating: "good",
        memo: "次は火を弱める"
      }
    }

    assert_redirected_to history_path
    follow_redirect!
    assert_response :success
    assert_select "h1", "履歴"
    assert_select ".history-item", text: /次は火を弱める/
    assert_select ".history-item", text: /good/
  end
end
