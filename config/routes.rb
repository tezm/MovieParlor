Rails.application.routes.draw do
  resources :ratings
  resources :movies
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  # root "posts#index"

  # Movie Parlor — pairwise tournament page
  get  'movie-parlor', to: 'parlor#show',  as: :movie_parlor
  post 'movie-parlor/pick', to: 'parlor#pick', as: :movie_parlor_pick
  post 'movie-parlor/reset', to: 'parlor#reset', as: :movie_parlor_reset

  # OMDb proxy endpoints
  scope :omdb do
    get :search, to: "omdb#search"
    get "id/:id", to: "omdb#by_id", as: :omdb_by_id
    get :title, to: "omdb#by_title"
    post 'id/:id/save', to: 'omdb#save_by_id', as: :save_omdb_by_id
  end
end
