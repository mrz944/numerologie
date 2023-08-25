Rails.application.routes.draw do
  devise_for :users

  root 'numerologies#new'
  get 'privacy_policy', to: 'static_pages#privacy_policy'

  resources :numerologies
  
end
