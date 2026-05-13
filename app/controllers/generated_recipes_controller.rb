# ABOUTME: Shows the full detail for one generated recipe candidate.
# ABOUTME: Provides entry points for saving and starting a cooking session.
class GeneratedRecipesController < ApplicationController
  def show
    @generated_recipe = GeneratedRecipe.find(params[:id])
  end
end
