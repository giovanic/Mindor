Rails.application.routes.draw do
  devise_for :users

  authenticated :user do
    root to: "dashboard#index", as: :authenticated_root
  end

  root to: redirect("/users/sign_in")

  get "up" => "rails/health#show", as: :rails_health_check

  resources :patients do
    resources :emergency_contacts, only: %i[new create destroy], shallow: true
    get :export, on: :member
  end

  resources :appointments do
    resource :consultation_record, only: %i[show new create edit update] do
      resources :session_recordings, only: %i[create destroy]
    end
    resource :payment, only: %i[show create]
  end

  resources :availabilities

  resources :notifications, only: %i[index update destroy] do
    collection do
      patch :mark_all_read
    end
  end

  post "webhooks/mercadopago", to: "mercadopago_webhooks#create", as: :mercadopago_webhook

  get "dashboard", to: "dashboard#index", as: :dashboard
end
