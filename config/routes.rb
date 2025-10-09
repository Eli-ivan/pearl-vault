Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # API routes
  namespace :api do
    resources :users, only: [ :create, :show, :update, :destroy ]

    resources :vaults, only: [ :index, :show, :create, :update, :destroy ] do
      resources :documents, only: [ :index, :create ]
      resources :memberships, only: [ :index, :create ]
    end

    resources :documents, only: [ :index, :show, :update, :destroy ]
    resources :memberships, only: [ :show, :update, :destroy ]
  end

  # Defines the root path route ("/")
  # root "posts#index"
end
