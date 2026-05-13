# ABOUTME: Shows saved generated recipes and completed cooking sessions.
# ABOUTME: Provides the MVP history view with ratings and cooking memos.
class HistoryController < ApplicationController
  def show
    @generated_recipes = GeneratedRecipe.recent.includes(:recipe_request)
    @completed_sessions = CookingSession.completed.recent.includes(:generated_recipe)
  end
end
