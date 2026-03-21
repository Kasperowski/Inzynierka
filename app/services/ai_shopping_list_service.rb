class AiShoppingListService
  ALLOWED_CATEGORIES = [
    'wypieki', 'hobby', 'dom_ogrod', 'elektronika', 'chemia', 'apteka',
    'zwierzeta', 'ubrania', 'sport', 'warzywa_owoce', 'nabial', 'pieczywo',
    'mieso', 'napoje', 'slodycze', 'mrozonki', 'inne'
  ].freeze

  def initialize(user_input)
    @user_input = user_input
    @client = OpenAI::Client.new(access_token: ENV.fetch("OPENAI_ACCESS_TOKEN"))
  end

  def call
    prompt = <<~PROMPT
      Jesteś inteligentnym asystentem kulinarnym i zakupowym.
      Użytkownik poda Ci gotową listę, przepis, albo tylko ogólny pomysł na posiłek (np. "romantyczna kolacja", "obiad dla 4 osób").
      Jeśli użytkownik podaje ogólny pomysł, TWOIM ZADANIEM JEST WYMYŚLIĆ pasujące do tego produkty i składniki (minimum 4-5 rzeczy).

      Zwróć wynik WYŁĄCZNIE jako czysty JSON w formacie:
      {
        "items": [
          { "name": "nazwa produktu", "quantity": "ilość i jednostka (np. 500g, 2 szt.)", "category": "kategoria_z_listy" }
        ]
      }
      WAŻNE: W polu 'category' musisz użyć DOKŁADNIE jednego z poniższych kluczy systemowych:
      #{ALLOWED_CATEGORIES.join(', ')}.

      Zasady przypisywania:
      - Chleb, bułki, bagietki -> "pieczywo".
      - Wino, woda, soki -> "napoje".
      - Ser, jogurt, jajka -> "nabial".
      - Świeczki, kwiaty, prezerwatywy -> "inne".

      Tekst użytkownika: "#{@user_input}"
    PROMPT

    response = @client.chat(
      parameters: {
        model: "gpt-4o-mini",
        messages: [{ role: "user", content: prompt }],
        response_format: { type: "json_object" },
        temperature: 0.6 # Zwiększamy wyobraźnię AI
      }
    )

    JSON.parse(response.dig("choices", 0, "message", "content"))
  rescue StandardError => e
    Rails.logger.error "BŁĄD AI: #{e.message}"
    nil
  end
end