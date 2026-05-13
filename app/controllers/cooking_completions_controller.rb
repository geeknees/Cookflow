# ABOUTME: Completes a cooking session with rating and user memo.
# ABOUTME: Redirects completed cooking records into the history page.
class CookingCompletionsController < ApplicationController
  def update
    cooking_session = CookingSession.find(params[:cooking_session_id])
    cooking_session.mark_cooked!(**completion_params.to_h.symbolize_keys)

    redirect_to history_path
  rescue ActiveRecord::RecordInvalid
    redirect_to cooking_session, alert: "評価を選んでください"
  end

  private

  def completion_params
    params.require(:cooking_session).permit(:rating, :memo)
  end
end
