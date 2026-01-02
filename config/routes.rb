Rails.application.routes.draw do
  # Mount Sidekiq Web UI
  require 'sidekiq/web'
  mount Sidekiq::Web => '/sidekiq'

  # Root route - Dashboard
  root 'dashboard#index'

  # Web UI routes
  resources :brands
  resources :carriers
  resources :templates
  
  resources :contact_lists do
    collection do
      get 'new', to: 'contact_lists#new', as: :new
    end
    member do
      get 'edit', to: 'contact_lists#edit'
      post :import_contacts
    end
  end
  
  resources :contacts, only: [:index]
  
  resources :interaction_logs, only: [:index, :show]
  
  resources :campaigns do
    collection do
      get 'new', to: 'campaigns#new', as: :new
    end
    member do
      get 'edit', to: 'campaigns#edit'
      post :toggle_status
    end
  end

  # API Routes
  namespace :api do
    namespace :v1 do
      # Brands
      resources :brands, only: [:show]

      # Contact Lists
      resources :contact_lists, only: [:index, :create, :show]

      # Contacts
      resources :contacts, only: [:create] do
        collection do
          post :import
        end
      end

      # Campaigns
      resources :campaigns, only: [:index, :create, :show, :update]
    end
  end

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check
end
