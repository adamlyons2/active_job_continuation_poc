Rails.application.routes.draw do
  root "users#index"

  post "users/queue_continuable_job"
  post "users/queue_regular_job"

  get "up" => "rails/health#show", as: :rails_health_check
end
