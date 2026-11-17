Rails.application.routes.draw do
  devise_for :users
  # devise_for :user2s
  resources :reports
  
  resources :posts do
    get 'submitted', on: :collection
    post :like, on: :member
  end
  
  resources :events do
    member do 
      post :toggle_interest
    end
  end

  resources :users
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  # root "posts#index"

  root "home#home"

  get 'es_pre', to: 'es_pre#es_pre'

  get "/career/roadmap", to: "career#roadmap", as: :career_roadmap

  get "/home", to: "home#home"

  get "/career", to: "career_center#career_center"

  # get "/", to: "users#index"

  devise_scope :user do
  get "/", to: "devise/sessions#new", as: :root_login
  end

  # root to: redirect("/users/sign_in")

end
