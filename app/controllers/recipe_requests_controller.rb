# ABOUTME: Handles the home form and generated candidate list for recipe requests.
# ABOUTME: Persists validated AI recipe candidates after a user submits constraints.
class RecipeRequestsController < ApplicationController
  def new
    @recipe_request = RecipeRequest.new(servings: 2, time_limit: "30分以内", mood: "ほっとする", skill_level: "初心者")
  end

  def create
    @recipe_request = RecipeRequest.new(recipe_request_params)

    if @recipe_request.invalid?
      render :new, status: :unprocessable_entity
      return
    end

    candidates = AiRecipeGenerator.new.generate(@recipe_request)

    RecipeRequest.transaction do
      @recipe_request.save!
      candidates.each do |candidate|
        @recipe_request.generated_recipes.create!(candidate)
      end
    end

    redirect_to @recipe_request
  rescue AiRecipeGenerator::InvalidResponseError => error
    @recipe_request.errors.add(:base, error.message)
    render :new, status: :unprocessable_entity
  end

  def show
    @recipe_request = RecipeRequest.includes(:generated_recipes).find(params[:id])
    @generated_recipes = @recipe_request.generated_recipes.order(:candidate_index)
  end

  private

  def recipe_request_params
    params.require(:recipe_request).permit(
      :ingredients,
      :servings,
      :time_limit,
      :mood,
      :skill_level,
      :avoid_ingredients,
      :notes,
      tools: []
    )
  end
end
