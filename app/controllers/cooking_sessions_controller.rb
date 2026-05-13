# ABOUTME: Creates and shows cooking sessions for selected recipes.
# ABOUTME: Loads recipe context and chat messages for in-cooking assistance.
class CookingSessionsController < ApplicationController
  def create
    generated_recipe = GeneratedRecipe.find(params[:generated_recipe_id])
    cooking_session = generated_recipe.cooking_sessions.create!

    redirect_to cooking_session
  end

  def show
    @cooking_session = CookingSession.includes(:generated_recipe, :cooking_messages).find(params[:id])
    @generated_recipe = @cooking_session.generated_recipe
    @cooking_messages = @cooking_session.cooking_messages.oldest_first
    @cooking_message = CookingMessage.new
  end
end
