Rails.application.routes.draw do
  root 'numerologies#create'

  resources :numerologies
end
