Rails.application.routes.draw do
  devise_for :users

  # user2sも実際に使用する場合のみ有効化
  # devise_for :user2s

  resources :reports
  resources :posts

  resources :events do
    member do
      post :toggle_interest
    end
  end

  resources :users

  get "up", to: "rails/health#show", as: :rails_health_check
  get "/login", to: "users#login"
  get "/career", to: "career_center#career_center"

  root "home#home"
end