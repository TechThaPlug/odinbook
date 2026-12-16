Rails.application.routes.draw do
  devise_for :users

  authenticated :user do
    root "home#index", as: :authenticated_root
  end

  unauthenticated do
    devise_scope :user do
      root "devise/sessions#new", as: :unauthenticated_root
    end
  end

  resource :profile, only: [ :show, :edit, :update ]

  resources :users, only: [ :index, :show ]

  resources :follow_requests, only: [ :index, :create, :destroy ] do
    member do
      patch :accept
      patch :reject
    end
  end

  resources :posts do
    resources :comments, only: [ :create, :destroy ]
    resources :likes, only: [ :create, :destroy ]
  end
end
