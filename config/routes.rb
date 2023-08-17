Rails.application.routes.draw do
  root 'numerologies#new'

  resources :numerologies
end
