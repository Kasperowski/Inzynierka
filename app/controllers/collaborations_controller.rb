class CollaborationsController < ApplicationController
  def create
    # Szukamy listy TYLKO w listach należących do current_user (właściciela)
    @shopping_list = current_user.shopping_lists.find_by(id: params[:shopping_list_id])

    if @shopping_list.nil?
      redirect_to shopping_lists_path, alert: "Tylko właściciel może udostępniać tę listę."
      return
    end

    user_to_share = User.find_by(email: params[:email])

    if user_to_share == current_user
      redirect_to @shopping_list, alert: "Nie możesz udostępnić listy samemu sobie."
    elsif user_to_share
      @shopping_list.users << user_to_share unless @shopping_list.users.include?(user_to_share)
      redirect_to @shopping_list, notice: "Lista udostępniona użytkownikowi #{user_to_share.email}"
    else
      redirect_to @shopping_list, alert: "Nie znaleziono użytkownika."
    end
  end
end