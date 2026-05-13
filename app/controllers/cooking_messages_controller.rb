# ABOUTME: Stores user cooking questions and assistant adjustment replies.
# ABOUTME: Sends the selected recipe and question to the AI advisor service.
class CookingMessagesController < ApplicationController
  def create
    cooking_session = CookingSession.find(params[:cooking_session_id])
    question = cooking_message_params.fetch(:content).to_s

    CookingSession.transaction do
      cooking_session.cooking_messages.create!(role: "user", content: question)
      advice = AiCookingAdvisor.new.advise(cooking_session, question)
      cooking_session.cooking_messages.create!(role: "assistant", content: advice)
    end

    redirect_to cooking_session
  rescue ActiveRecord::RecordInvalid
    redirect_to cooking_session, alert: "質問を入力してください"
  end

  private

  def cooking_message_params
    params.require(:cooking_message).permit(:content)
  end
end
