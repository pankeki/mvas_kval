Rails.application.routes.draw do
  devise_for :users, controllers: {
    registrations: "users/registrations"
  }
  get "vet_visit/index"
  get "vet_visit/new"
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  # root "posts#index"

  root "dashboard#index"

  get "search", to: "search#index", as: :search

  # get "pets", to: "pet#index", as: :pets
  # get "pets/new", to: "pet#new", as: :new_pet
  # post "pets", to: "pet#create"
  # get "pets/:id", to: "pet#show", as: :pet
  resources :pets, controller: "pet", only: [:index, :new, :create, :show, :edit, :update, :destroy]

  get "vaccinations", to: "vaccination#index", as: :vaccinations
  get "vaccinations/new", to: "vaccination#new", as: :new_vaccination
  post "vaccinations", to: "vaccination#create"
  get "vaccinations/:id/edit", to: "vaccination#edit", as: :edit_vaccination
  patch "vaccinations/:id", to: "vaccination#update", as: :vaccination
  delete "vaccinations/:id", to: "vaccination#destroy"

  get "vet_visits", to: "vet_visit#index", as: :vet_visits
  get "vet_visits/pets/:pet_id/health_history",
      to: "vet_visit#health_history",
      as: :pet_health_history
  get "vet_visits/new", to: "vet_visit#new", as: :new_vet_visit
  post "vet_visits", to: "vet_visit#create"
  get "vet_visits/:id/edit", to: "vet_visit#edit", as: :edit_vet_visit
  patch "vet_visits/:id", to: "vet_visit#update"
  delete "vet_visits/:id", to: "vet_visit#destroy", as: :vet_visit

  get "medications", to: "medication#index", as: :medications
  get "medications/new", to: "medication#new", as: :new_medication
  post "medications", to: "medication#create"
  get "medications/:id/edit", to: "medication#edit", as: :edit_medication
  patch "medications/:id", to: "medication#update", as: :medication
  delete "medications/:id", to: "medication#destroy", as: :medication_course

  get "notifications", to: "notification#index", as: :notifications
  patch "notifications/:id/read", to: "notification#mark_as_read", as: :mark_notification_as_read
  patch "notifications/read_all", to: "notification#mark_all_as_read", as: :mark_all_notifications_as_read

  get "settings", to: "settings#index", as: :settings

  namespace :admin do
    root "dashboard#index"

    resources :users, only: [:index, :show, :edit, :update, :destroy]
    resources :pets, only: [:index, :show]
    resources :system_configurations, only: [:index, :update]
    resources :vaccinations, only: [:index, :show]
    resources :vet_visits, only: [:index, :show] do
      collection do
        get :health_history
      end
    end
    resources :medication_courses, only: [:index, :show]
    resources :notifications, only: [:index, :show]
    resources :vaccines
    resources :medications
  end
end
