class ShoppingListsController < ApplicationController
  # ZAKTUALIZOWANE: Dodano add_from_ai na samym początku
  before_action :set_shopping_list, only: %i[ show edit update destroy add_from_ai ]
  # Dodatkowe zabezpieczenie: tylko właściciel może edytować i usuwać całą listę
  before_action :authorize_owner!, only: %i[ edit update destroy ]

  # GET /shopping_lists
  def index
    # Pobieramy listy własne i udostępnione, uniq usuwa ewentualne duplikaty
    @shopping_lists = (current_user.shopping_lists + current_user.shared_lists).uniq
  end

  # GET /shopping_lists/1
  def show
    # @shopping_list jest już ustawione przez set_shopping_list
    @item = @shopping_list.items.build
  end

  # GET /shopping_lists/new
  def new
    @shopping_list = current_user.shopping_lists.build
  end

  # GET /shopping_lists/1/edit
  def edit
  end

  # POST /shopping_lists
  def create
    @shopping_list = current_user.shopping_lists.build(shopping_list_params)

    if @shopping_list.save
      # SPRAWDZAMY LOGIKĘ AUTOMATYCZNEGO GENEROWANIA
      if params[:auto_generate] == '1'
        ListGeneratorService.new(@shopping_list).call
      end

      redirect_to @shopping_list, notice: 'Lista została utworzona.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  # POST /shopping_lists/create_from_ai
  def create_from_ai
    # 1. Pobieramy tekst od użytkownika (np. z pola tekstowego w widoku)
    user_input = params[:ai_input]

    if user_input.blank?
      return redirect_to new_shopping_list_path, alert: "Wpisz coś, aby AI mogło wygenerować listę!"
    end

    # 2. Wywołujemy Twój serwis AI
    ai_service = AiShoppingListService.new(user_input)
    ai_response = ai_service.call

    if ai_response && ai_response["items"].present?
      # 3. Tworzymy nową listę dla użytkownika
      @shopping_list = current_user.shopping_lists.build(name: "Lista AI: #{user_input.truncate(20)}")

      if @shopping_list.save
        # 4. Tworzymy przedmioty na podstawie odpowiedzi z AI
        ai_response["items"].each do |item_data|
          @shopping_list.items.create!(
            name: item_data["name"],
            quantity: item_data["quantity"],
            category: item_data["category"] # AI od razu przypisuje kategorię!
          )
        end
        redirect_to @shopping_list, notice: "AI wygenerowało i pogrupowało Twoją listę!"
      else
        render :new, status: :unprocessable_entity
      end
    else
      redirect_to new_shopping_list_path, alert: "Nie udało się wygenerować listy. Spróbuj inaczej sformułować tekst."
    end
  end

  # POST /shopping_lists/:id/add_from_ai
  def add_from_ai
    user_input = params[:ai_input]

    if user_input.blank?
      return redirect_to @shopping_list, alert: "Wpisz coś, aby AI mogło dodać produkty!"
    end

    # Wywołujemy ten sam serwis AI
    ai_response = AiShoppingListService.new(user_input).call

    if ai_response && ai_response["items"].present?
      # Dodajemy wygenerowane produkty do OBECNEJ listy
      ai_response["items"].each do |item_data|
        @shopping_list.items.create(
          name: item_data["name"],
          quantity: item_data["quantity"],
          category: item_data["category"]
        )
      end
      redirect_to @shopping_list, notice: "AI dodało nowe produkty do Twojej listy! ✨"
    else
      redirect_to @shopping_list, alert: "Nie udało się wygenerować produktów. Spróbuj inaczej sformułować tekst."
    end
  end

  # PATCH/PUT /shopping_lists/1
  def update
    if @shopping_list.update(shopping_list_params)
      redirect_to @shopping_list, notice: "Nazwa listy została zaktualizowana.", status: :see_other
    else
      render :edit, status: :unprocessable_entity
    end
  end

  # DELETE /shopping_lists/1
  def destroy
    @shopping_list.destroy!
    redirect_to shopping_lists_path, notice: "Lista została usunięta.", status: :see_other
  end

  private

  def set_shopping_list
    # Szukamy listy, do której użytkownik ma prawo (właściciel lub współpracownik)
    @shopping_list = ShoppingList.where(id: params[:id])
                                 .left_outer_joins(:collaborations)
                                 .where("shopping_lists.user_id = ? OR collaborations.user_id = ?", current_user.id, current_user.id)
                                 .distinct
                                 .first

    if @shopping_list.nil?
      redirect_to shopping_lists_path, alert: "Nie znaleziono listy lub brak uprawnień."
    end
  end

  # Nowa metoda sprawdzająca, czy użytkownik jest faktycznym właścicielem (do edycji/usuwania)
  def authorize_owner!
    unless @shopping_list.user == current_user
      redirect_to @shopping_list, alert: "Tylko właściciel może zarządzać tą listą."
    end
  end

  def shopping_list_params
    params.require(:shopping_list).permit(:name)
  end
end