class User < ApplicationRecord
  # Konfiguracja Devise
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable,
         :confirmable, :lockable

  # RELACJE - TO TEGO BRAKUJE:
  has_many :shopping_lists, dependent: :destroy
  has_many :collaborations, dependent: :destroy
  has_many :shared_lists, through: :collaborations, source: :shopping_list

  # Walidacja hasła
  validate :password_complexity

  def password_complexity
    return if password.blank? || password =~ /^(?=.*?[A-Z])(?=.*?[a-z])(?=.*?[0-9])(?=.*?[#?!@$%^&*-]).{8,}$/
    errors.add :base, 'Hasło musi zawierać co najmniej 8 znaków, w tym wielką literę, cyfrę i znak specjalny'
  end
end