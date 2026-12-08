Rails.application.routes.draw do
  devise_for :users
  resources :users, path: "members"

  # user2sを実際に使用する場合のみ有効化
  # devise_for :user2s

  resources :reports

  resources :posts do
    get :submitted, on: :collection
    post :like, on: :member
  end

  resources :events do
    post :toggle_interest, on: :member
  end

  resources :users,
            only: %i[index show edit update destroy]

  get "up",
      to: "rails/health#show",
      as: :rails_health_check

  # /loginでもDeviseのログイン画面を表示
  get "/login",
      to: redirect("/users/sign_in")

  get "/career",
      to: "career_center#career_center",
      as: :career

  get "/career/roadmap",
      to: "career#roadmap",
      as: :career_roadmap

  get "/es_pre",
      to: "es_pre#es_pre",
      as: :es_pre

  root "home#home"
end
