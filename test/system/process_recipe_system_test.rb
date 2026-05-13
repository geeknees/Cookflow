# ABOUTME: Verifies the Process Recipe MVP through user-visible controls.
# ABOUTME: Covers an end-to-end happy path without relying on JavaScript.
require "application_system_test_case"

class ProcessRecipeSystemTest < ApplicationSystemTestCase
  test "generates a recipe and records cooking feedback" do
    visit root_path

    fill_in "材料", with: "卵、玉ねぎ、米"
    select "2人分", from: "人数"
    select "30分以内", from: "時間"
    select "ほっとする", from: "気分"
    select "初心者", from: "スキル"
    check "フライパン"
    fill_in "避けたい材料", with: "牛乳"
    fill_in "メモ", with: "洗い物を少なく"
    click_on "レシピを考える"

    assert_text "レシピ候補"
    assert_selector ".recipe-card", count: 3

    first(".recipe-card").click_on "これを作る"
    assert_button "調理を開始する"
    click_on "調理を開始する"

    assert_text "調理中"
    fill_in "質問", with: "玉ねぎが焦げそうです"
    click_on "相談する"

    assert_text "玉ねぎが焦げそうです"
    choose "good"
    fill_in "作ったメモ", with: "次は火を弱める"
    click_on "完了する"

    assert_text "履歴"
    assert_text "次は火を弱める"
  end
end
