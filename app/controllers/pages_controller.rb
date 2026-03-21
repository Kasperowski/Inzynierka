class PagesController < ApplicationController
  # Pozwól na dostęp do akcji :home bez logowania
  skip_before_action :authenticate_user!, only: [:home]

  def home
  end
end