Rails.application.routes.draw do
  # devise_for :user2s
  resources :reports
  #add
  resources :markers
  
  resources :posts do
    get 'submitted', on: :collection
  end
  # add_end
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

  get "/login", to: "users#login"

  get "/career", to: "career_center#career_center"
  #ホームへのルート
  root "home#home"
  get "/", to: "home#home"

end

