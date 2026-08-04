Rails.application.routes.draw do
  root "pages#home"
  get "about"   => "pages#about",   as: :about
  get  "contact" => "pages#contact",     as: :contact
  post "contact" => "enquiries#create",  as: :enquiries

  resources :projects, only: [:index, :show]

  namespace :admin do
    resources :enquiries, only: [:index]
  end

  get "up" => "rails/health#show", as: :rails_health_check

  # Silence favicon.ico requests (no content) until a real favicon is added
  get "favicon.ico", to: proc { [204, {}, []] }
end
