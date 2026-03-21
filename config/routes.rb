Rails.application.routes.draw do
  devise_for :users
  root "pages#home"

  resources :shopping_lists do

    # 1. ŚCIEŻKA DLA WIDOKU SHOW (Dodawanie do otwartej listy)
    member do
      post :add_from_ai
    end

    # 2. ŚCIEŻKA DLA WIDOKU NEW (Tworzenie zupełnie nowej listy - opcjonalnie, jeśli tego używasz)
    collection do
      post :create_from_ai
    end

    # Produkty przypisane do listy
    resources :items, only: [:create, :destroy] do
      member do
        patch :toggle
      end
    end

    # Udostępnianie listy
    resources :collaborations, only: [:create, :destroy]
  end
end