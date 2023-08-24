Rails.application.routes.draw do
  devise_for :users
  root 'numerologies#new'

  resources :numerologies
end
