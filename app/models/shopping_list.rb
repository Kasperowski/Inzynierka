class ShoppingList < ApplicationRecord

    belongs_to :user
      # To dodajemy:
      has_many :items, dependent: :destroy

      has_many :collaborations, dependent: :destroy
      has_many :users, through: :collaborations

end
