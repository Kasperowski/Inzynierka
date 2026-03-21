class ItemsController < ApplicationController
  before_action :set_shopping_list

  def create
    @item = @shopping_list.items.build(item_params)

    if @item.save
      redirect_to @shopping_list, notice: "Dodano produkt!"
    else
      redirect_to @shopping_list, alert: "Błąd podczas dodawania."
    end
  end

  def destroy
    @item = @shopping_list.items.find(params[:id])
    @item.destroy
    redirect_to @shopping_list, notice: "Produkt usunięty.", status: :see_other
  end

  def toggle
    @item = @shopping_list.items.find(params[:id])
    @item.update(completed: !@item.completed)

    redirect_to @shopping_list, status: :see_other
  end

  private

  def set_shopping_list
    # Szukamy listy, która należy do usera LUB została mu udostępniona
    @shopping_list = ShoppingList.where(id: params[:shopping_list_id])
                                 .left_outer_joins(:collaborations)
                                 .where("shopping_lists.user_id = ? OR collaborations.user_id = ?", current_user.id, current_user.id)
                                 .distinct
                                 .first

    if @shopping_list.nil?
      redirect_to shopping_lists_path, alert: "Brak dostępu do tej listy."
    end
  end

  def item_params
      # Zwróć uwagę na :quantity w nawiasie!
      params.require(:item).permit(:name, :quantity)
    end
end