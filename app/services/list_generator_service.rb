class ListGeneratorService
  require 'did_you_mean'

  # Słowa ignorowane (spójniki, przyimki) - zapobiegają fałszywym dopasowaniom
  STOP_WORDS = %w[i w z na do dla o od bez przy pod nad ku ale czy]

DEFINITIONS = {
    # ==========================================
    # 🍳 PRZEPISY I KUCHNIA (To o co prosiłeś!)
    # ==========================================
    wypieki: {
      keywords: %w[ciasto pieczenie sernik szarlotka babka tort urodzinowy mąka cukier wypieki],
      items: ['Mąka pszenna', 'Cukier', 'Jajka', 'Proszek do pieczenia', 'Cukier wanilinowy', 'Masło', 'Mleko', 'Olej', 'Aromat do ciasta', 'Papier do pieczenia']
    },
    pizza_domowa: {
      keywords: %w[pizza domowa włoska robimy pizzę drożdże],
      items: ['Mąka (typ 00 lub pszenna)', 'Drożdże świeże/suszone', 'Oliwa z oliwek', 'Sos pomidorowy', 'Mozzarella', 'Oregano', 'Bazylia']
    },
    nalesniki: {
      keywords: %w[naleśniki nalesniki pankejki pancakes],
      items: ['Mąka', 'Mleko', 'Jajka', 'Woda gazowana', 'Olej', 'Dżem', 'Nutella', 'Cukier puder']
    },
    obiad_domowy: {
      keywords: %w[obiad kotlety schabowe ziemniaki mizeria niedzielny],
      items: ['Schab', 'Bułka tarta', 'Jajka', 'Ziemniaki', 'Ogórki', 'Śmietana', 'Koperek', 'Olej do smażenia']
    },
    spaghetti: {
      keywords: %w[spaghetti bolognese makaron pasta],
      items: ['Makaron spaghetti', 'Mięso mielone', 'Pomidory w puszce', 'Cebula', 'Czosnek', 'Parmezan', 'Zioła prowansalskie']
    },

    # ==========================================
    # 🛒 SKLEPY SPECJALISTYCZNE
    # ==========================================
    muzyczny: {
      keywords: %w[muzyczny riff salon muzyczny instrumenty guitar center rock'n'roll],
      items: ['Struny', 'Kostki do gry', 'Kabel Jack', 'Pałki perkusyjne', 'Nuty', 'Stroik', 'Płyn do czyszczenia instrumentu']
    },
    ksiegarnia: {
      keywords: %w[księgarnia empik świat książki tania książka literatura],
      items: ['Książka', 'Zakładka do książek', 'Gra planszowa', 'Zeszyt', 'Długopis', 'Kalendarz', 'Karta podarunkowa']
    },
    zoologiczny: {
      keywords: %w[zoologiczny maxi zoo kakadu dla psa dla kota pupila],
      items: ['Karma sucha', 'Karma mokra', 'Przysmaki', 'Żwirek', 'Woreczki na odchody', 'Zabawka']
    },
    apteka: {
      keywords: %w[apteka doz gemini ziko leki recepta przeziębienie grypa],
      items: ['Leki przeciwbólowe', 'Witaminy', 'Syrop na kaszel', 'Plastry', 'Woda utleniona', 'Chusteczki higieniczne', 'Probiotyk']
    },
    pasmanteria: {
      keywords: %w[pasmanteria szycie krawiec nici guziki],
      items: ['Nici', 'Igły', 'Guziki', 'Zamek błyskawiczny', 'Wstążka', 'Agrafki', 'Gumka']
    },
    papierniczy: {
      keywords: %w[papierniczy biurowy artykuły szkolne],
      items: ['Papier ksero', 'Długopisy', 'Ołówki', 'Klej', 'Taśma klejąca', 'Koperty', 'Teczki', 'Segregator']
    },

    # ==========================================
    # 🛒 MARKET SPOŻYWCZY I DROGERIE
    # ==========================================
    sklep_spozywczy: {
      keywords: %w[biedronka biedra lidl lidlu dino auchan kaufland carrefour kerfur żabka zabka tesco stokrotka lewiatan polomarket],
      items: ['Pieczywo', 'Masło', 'Mleko', 'Jajka', 'Ser żółty', 'Szynka', 'Woda mineralna', 'Warzywa', 'Owoce', 'Papier toaletowy', 'Olej']
    },
    drogeria: {
      keywords: %w[rossmann hebe natura superpharm douglas sephora drogeria kosmetyki],
      items: ['Szampon', 'Żel pod prysznic', 'Pasta do zębów', 'Dezodorant', 'Mydło', 'Papier toaletowy', 'Chusteczki nawilżane', 'Proszek do prania']
    },

    # ==========================================
    # 🛠️ BUDOWLANE, MEBLOWE, ELEKTRONIKA
    # ==========================================
    market_budowlany: {
      keywords: %w[castorama leroy merlin lerua obi mrówka mrowka bricomarche brico jula majster budowlany],
      items: ['Żarówki', 'Przedłużacz', 'Taśma naprawcza', 'Klej "Kropelka"', 'Baterie AA/AAA', 'Wkręty', 'Śrubokręt']
    },
    meblowy: {
      keywords: %w[ikea jysk agata brw black red white homla home&you pepco action tedi],
      items: ['Świeczki', 'Serwetki', 'Pojemniki na żywność', 'Wieszaki', 'Ręczniki', 'Pościel', 'Baterie']
    },
    elektromarket: {
      keywords: %w[media markt expert euro rtv agd x-kom morele neonet],
      items: ['Kabel HDMI', 'Kabel USB-C', 'Baterie', 'Listwa zasilająca', 'Pendrive', 'Słuchawki', 'Ładowarka']
    },
    sportowy: {
      keywords: %w[decathlon martessport go sport 4f nike adidas],
      items: ['Skarpetki sportowe', 'Bidon', 'Ręcznik szybkoschnący', 'Batony energetyczne', 'Odzież termoaktywna']
    },
    odziezowy: {
      keywords: %w[h&m zara reserved sinsay cropp house mohito primark c&a],
      items: ['T-shirt', 'Skarpetki', 'Bielizna', 'Spodnie', 'Bluza']
    },

    # ==========================================
    # 🚗 KATEGORIE TEMATYCZNE (AUTO, DOM, OKAZJE)
    # ==========================================
    auto_ogolne: {
      keywords: %w[samochód auta auto samochodu wóz fura kierowca],
      items: ['Płyn do spryskiwaczy', 'Zapach do auta', 'Skrobaczka', 'Chusteczki do kokpitu']
    },
    auto_serwis: {
      keywords: %w[serwis naprawa mechanik warsztat olej wymiana przegląd awaria],
      items: ['Olej silnikowy', 'Filtr oleju', 'Żarówki', 'Bezpieczniki', 'Płyn chłodniczy', 'Lejek']
    },
    auto_mycie: {
      keywords: %w[myjnia mycie czyszczenie plak odkurzanie woskowanie],
      items: ['Szampon samochodowy', 'Gąbka', 'Wosk', 'Czernidło do opon', 'Ścierka z irchy']
    },
    sprzatanie: {
      keywords: %w[sprzątanie porządki czyszczenie błysk mop odkurzanie chemia],
      items: ['Płyn do szyb', 'Płyn do podłóg', 'Ręcznik papierowy', 'Worki na śmieci', 'Gąbki', 'Płyn do naczyń', 'Domestos', 'Ocet']
    },
    remont: {
      keywords: %w[remont malowanie budowa wykończenie farba tynkowanie odświeżanie gładź],
      items: ['Farba', 'Pędzle', 'Wałek', 'Taśma malarska', 'Folia ochronna', 'Rozpuszczalnik', 'Grunt']
    },
    ogrod: {
      keywords: %w[ogród działka rośliny sadzenie wiosna jesień grabienie],
      items: ['Ziemia do kwiatów', 'Nawozy', 'Nasiona', 'Rękawice ogrodowe', 'Worki na odpady zielone']
    },
    zakupy_spozywcze: {
      keywords: %w[lodówka zapasy jedzenie spożywka głód kolacja śniadanie], # usunąłem 'obiad' stąd, bo jest teraz w przepisach
      items: ['Papier toaletowy', 'Mleko', 'Masło', 'Chleb', 'Jajka', 'Woda', 'Ser', 'Szynka', 'Warzywa', 'Owoce']
    },
    dieta_fit: {
      keywords: %w[dieta fit zdrowie odchudzanie siłownia redukcja],
      items: ['Kurczak', 'Ryż', 'Warzywa', 'Oliwa z oliwek', 'Orzechy', 'Płatki owsiane', 'Woda', 'Jogurt naturalny']
    },
    urodziny: {
      keywords: %w[urodziny urodzinowa jubileusz 18stka osiemnastka], # usunąłem 'tort' stąd, żeby nie dublować z pieczeniem
      items: ['Tort (gotowy)', 'Świeczki', 'Balony', 'Talerzyki papierowe', 'Soki', 'Przekąski', 'Prezent', 'Serwetki']
    },
    impreza: {
      keywords: %w[impreza domówka party melanż goście spotkanie andrzejki sylwester karnawał parapetówka],
      items: ['Chipsy', 'Paluszki', 'Orzeszki', 'Soki', 'Cola', 'Lód w kostkach', 'Plastikowe kubeczki', 'Pizza']
    },
    grill: {
      keywords: %w[grill grilla grillowanie ognisko majówka kiełbasa karkówka],
      items: ['Węgiel', 'Rozpałka', 'Tacki aluminiowe', 'Kiełbasa', 'Karkówka', 'Ketchup', 'Musztarda', 'Pieczywo']
    },
    swieta: {
      keywords: %w[święta boże narodzenie wigilia wielkanoc choinka],
      items: ['Opłatek', 'Pierogi', 'Barszcz', 'Prezenty', 'Papier pakowy', 'Ryba', 'Ciasto', 'Choinka', 'Majonez']
    },
    podroz: {
      keywords: %w[wyjazd wakacje urlop podróż ferie góry morze walizka brazylia egipt turcja hiszpania włochy chorwacja],
      items: ['Paszport', 'Bilety', 'Krem z filtrem', 'Okulary przeciwsłoneczne', 'Klapki', 'Aparat', 'Ładowarka', 'Powerbank']
    },
    szkola: {
      keywords: %w[szkoła szkolna szkołu lekcje plecak zeszyty wrzesień],
      items: ['Zeszyty', 'Długopisy', 'Ołówki', 'Gumka', 'Linijka', 'Blok rysunkowy', 'Kredki', 'Okładki']
    }
  }

  def initialize(shopping_list)
    @shopping_list = shopping_list
  end

  def call
    # 1. Pobieramy input i czyścimy
    # Zamieniamy polskie znaki w CAŁEJ nazwie przed podziałem, żeby łatwiej dzielić
    user_input = normalize(@shopping_list.name.to_s.downcase)

    # Dzielimy po spacjach i znakach interpunkcyjnych
    user_words = user_input.split(/[\s,.-]+/)

    found_items = []

    DEFINITIONS.each do |key, data|
      keywords = data[:keywords]

      # Sprawdzamy każde słowo wpisane przez użytkownika
      match_found = user_words.any? do |user_word|
        # KROK A: Ignorujemy słowa STOPU
        next false if STOP_WORDS.include?(user_word)

        # KROK B: Ignorujemy bardzo krótkie słowa
        next false if user_word.length < 3

        keywords.any? do |keyword|
          norm_key = normalize(keyword)

          # 1. Idealne dopasowanie
          exact = (user_word == norm_key)

          # 2. Zawieranie (Bezpieczne):
          # Słowo użytkownika zawiera słowo kluczowe (np. "biedronce" zawiera "biedron")
          # Słowo kluczowe zawiera słowo użytkownika -> TYLKO jeśli słowo usera ma min. 4 znaki
          contains = user_word.include?(norm_key) || (norm_key.include?(user_word) && user_word.length > 3)

          # 3. Literówki (Levenshtein) - dla słów > 4 znaki
          fuzzy = false
          if user_word.length > 4 && norm_key.length > 4
            distance = DidYouMean::Levenshtein.distance(user_word, norm_key)
            fuzzy = distance <= 2
          end

          exact || contains || fuzzy
        end
      end

      if match_found
        found_items.concat(data[:items])
      end
    end

    # Zapis do bazy - usuwamy duplikaty
    found_items.uniq.each do |item_name|
      @shopping_list.items.create(name: item_name, quantity: 1, completed: false)
    end
  end

  private

  def normalize(str)
    # Usuwamy polskie znaki dla łatwiejszego porównania
    str.tr('ąęćłńóśźż', 'aeclnoszz')
  end
end