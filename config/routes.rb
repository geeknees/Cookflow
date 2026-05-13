# ABOUTME: Defines the Process Recipe web routes for requests, recipes, cooking, and history.
# ABOUTME: Keeps the MVP navigation resource-oriented for Rails controllers.
Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  root "recipe_requests#new"

  resources :recipe_requests, only: %i[new create show]

  resources :generated_recipes, only: %i[show] do
    resource :save, only: %i[create], controller: "generated_recipe_saves"
    resources :cooking_sessions, only: %i[create], shallow: true
  end

  resources :cooking_sessions, only: %i[show] do
    resources :cooking_messages, only: %i[create]
    resource :completion, only: %i[update], controller: "cooking_completions"
  end

  resource :history, only: %i[show], controller: "history"
end
