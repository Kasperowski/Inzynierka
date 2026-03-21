class ChangeQuantityToStringInItems < ActiveRecord::Migration[7.0]
  def up
    change_column :items, :quantity, :string
  end

  def down
    change_column :items, :quantity, :integer
  end
end