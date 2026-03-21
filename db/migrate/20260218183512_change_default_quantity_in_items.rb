class ChangeDefaultQuantityInItems < ActiveRecord::Migration[7.1]
  def change
    # 1. Zmieniamy domyślną wartość na 1
    change_column_default :items, :quantity, from: nil, to: 1

    # 2. Ustawiamy null: false (baza nie pozwoli zapisać pustej wartości)
    # Ale najpierw musimy naprawić istniejące rekordy!
    up_only do
      Item.where(quantity: nil).update_all(quantity: 1)
    end

    change_column_null :items, :quantity, false
  end
end