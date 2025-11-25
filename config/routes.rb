Rails.application.routes.draw do
  devise_for :users

  get "/.well-known/appspecific/com.chrome.devtools.json",
      to: proc { [ 204, { "Content-Type" => "application/json" }, [ "{}" ] ] }

  get "/dashboard", to: "static#dashboard"
  get :landing,     to: "static#landing"
  resource :profile, only: %i[show edit update]

  namespace :admin do
    resources :users, only: %i[index new create] do
      post :create_admin, on: :collection
      post :create_owner, on: :collection
    end
  end

  resources :restaurants do
    resources :locations
    resources :tables
    resources :menus
    resources :menu_items
    resources :staffs,      only: %i[index new create edit update destroy]
    resources :roles,       only: %i[index create update destroy], controller: "restaurant_roles"
    resources :permissions, only: %i[index create destroy],        controller: "restaurant_permissions"
  end


  get "up"             => "rails/health#show",        as: :rails_health_check
  get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
  get "manifest"       => "rails/pwa#manifest",       as: :pwa_manifest

  root "static#landing"
end
