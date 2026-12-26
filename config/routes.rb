Rails.application.routes.draw do
  # LINE Webhook
  post "line/webhook", to: "line_webhook#callback"

  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Authentication
  resources :members, only: [ :new, :create, :show ]
  resource :session, only: [ :new, :create, :destroy ]
  get "/login", to: "sessions#new", as: :login
  delete "/logout", to: "sessions#destroy", as: :logout

  # Profile
  resource :profile, only: [ :show, :edit, :update ], controller: "profiles"

  # Fortune Readings
  resources :fortune_readings, only: [ :index, :show ] do
    collection do
      get :daily
      get :weekly
      get :monthly
    end
  end

  # Payments
  resources :payments, only: [ :index, :new, :create, :show ] do
    member do
      get :check_status
      patch :cancel
    end
    collection do
      get :history
    end
  end

  # Defines the root path route ("/")
  root "sessions#new"

  # OmniAuth LINE callback (request phase is provided by middleware at /auth/line)
  post "/auth/line", to: "sessions#line_unavailable"
  match "/auth/:provider/callback", to: "sessions#omniauth", via: [ :get, :post ]
  get "/auth/failure", to: "sessions#omniauth_failure"
end
