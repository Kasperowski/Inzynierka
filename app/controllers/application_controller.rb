class ApplicationController < ActionController::Base
  # Wymagaj zalogowania dla wszystkich akcji w aplikacji
  before_action :authenticate_user!

  # Dodajemy informację o próbach logowania, jeśli wystąpił błąd w Devise
  before_action :add_login_attempts_info, if: :devise_controller?

  # Domyślne ustawienia Rails 7
  allow_browser versions: :modern

  # Zapewnia odświeżenie cache-u przy zmianach w importmapach (JS)
  # Uwaga: Jeśli używasz starszej wersji Rails lub specyficznej konfiguracji,
  # upewnij się, że ta metoda jest dostępna.
  # stale_when_importmap_changes

  private

 def add_login_attempts_info
   # 1. Czyścimy alerty, jeśli właśnie udało się zalogować (rozwiązuje problem nieznikania)
   if user_signed_in? && flash[:alert].present?
     # Jeśli komunikat zawiera słowa o błędzie logowania, usuń go
     if flash[:alert].include?("Nieprawidłowy") || flash[:alert].include?("prób")
       flash[:alert] = nil
     end
   end

   # 2. Obsługa licznika dla wszystkich (bardziej agresywne wyszukiwanie)
   if flash[:alert].present? && params[:controller] == 'devise/sessions' && params[:action] == 'create'
     # Przeładowujemy dane użytkownika z bazy, by mieć aktualny failed_attempts
     user = User.find_by(email: params[:user][:email])

     if user
       # Wymuszamy odświeżenie obiektu z bazy
       user.reload

       if user.access_locked?
         unlock_time = user.locked_at + Devise.unlock_in
         flash.now[:alert] = "Twoje konto jest zablokowane. Zostanie odblokowane o: #{unlock_time.strftime('%H:%M')}."
       elsif user.failed_attempts > 0
         max_attempts = Devise.maximum_attempts
         remaining = max_attempts - user.failed_attempts

         if remaining > 0
           # Używamy flash.now, aby komunikat nie "wisiał" po przejściu na inną stronę
           flash.now[:alert] = "Nieprawidłowy adres e-mail lub hasło. Pozostało prób: #{remaining} z #{max_attempts}."
         end
       end
     end
   end
 end
 end