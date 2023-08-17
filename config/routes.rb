Rails.application.routes.draw do
  root 'numerologies#index'

  resources :numerologies
end
