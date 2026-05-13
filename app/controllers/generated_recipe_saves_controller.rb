# ABOUTME: Marks a generated recipe candidate as saved for later viewing.
# ABOUTME: Keeps save behavior separate from recipe detail rendering.
class GeneratedRecipeSavesController < ApplicationController
  def create
    generated_recipe = GeneratedRecipe.find(params[:generated_recipe_id])
    generated_recipe.save_for_later!

    redirect_to generated_recipe, notice: "保存しました"
  end
end
