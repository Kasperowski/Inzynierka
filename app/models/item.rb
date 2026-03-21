class Item < ApplicationRecord
  belongs_to :shopping_list
  before_save :assign_category

  # POPRAWIONY SŁOWNIK
  # Używamy ['...', '...'] zamiast %w[...] tam, gdzie są spacje,
  # żeby uniknąć błędu z "lód w kostkach" -> "w"
  CATEGORIES_MAPPING = {
    # 1. Pieczenie i Wypieki (Specyficzne - sprawdzamy najpierw)
    'wypieki' => [
      'proszek do pieczenia', 'papier do pieczenia', 'cukier', 'wanilinowy',
      'aromat', 'drożdże', 'mąka', 'soda oczyszczona', 'masa makowa', 'polewa',
      'nutella', 'dżem', 'budyń', 'kakao', 'bułka tarta', 'posypka', 'skrobia'
    ],

    # 2. Hobby i Biuro
    'hobby' => [
      'książka', 'gra planszowa', 'zakładka', 'karta podarunkowa',
      'struny', 'kostki do gry', 'kabel jack', 'pałki perkusyjne', 'nuty', 'stroik', 'instrument',
      'zeszyt', 'długopis', 'ołówek', 'papier ksero', 'klej', 'koperty', 'teczka', 'segregator', 'kalendarz', 'blok'
    ],

    # 3. Narzędzia, Dom i Ogród
    'dom_ogrod' => [
      'śruba', 'śruby', 'wkręt', 'wkręty', 'śrubokręt', 'młotek', 'pędzel', 'farba', 'doniczka',
      'ziemia', 'nasiona', 'grabie', 'wiertarka', 'wałek', 'taśma', 'klej', 'gwoździe',
      'rozpuszczalnik', 'grunt', 'uszczelka', 'przedłużacz', 'bateria', 'baterie', 'żarówka'
    ],

    # 4. Elektronika
    'elektronika' => [
      'kabel', 'ładowarka', 'usb', 'hdmi', 'myszka', 'klawiatura', 'słuchawki', 'telefon',
      'smartfon', 'pendrive', 'rtv', 'agd', 'pralka', 'lodówka', 'pilot', 'powerbank'
    ],

    # 5. Chemia (Tu dodaliśmy worki!)
    'chemia' => [
      'płyn do naczyń', 'płyn do podłóg', 'płyn do szyb', 'proszek do prania',
      'kapsułki', 'mydło', 'szampon', 'papier toaletowy', 'ręcznik papierowy',
      'gąbka', 'domestos', 'pasta do zębów', 'szczoteczka', 'kosmetyki',
      'dezodorant', 'żel pod prysznic', 'podpaski', 'chusteczki', 'ocet',
      'worki na śmieci', 'worki', 'ścierka', 'zmywak'
    ],

    # 6. Apteka
    'apteka' => [
      'lek', 'leki', 'witaminy', 'syrop', 'tabletki', 'plaster', 'bandaż',
      'woda utleniona', 'ibuprom', 'apap', 'gardło', 'probiotyk'
    ],

    # 7. Zwierzęta
    'zwierzeta' => [
      'karma', 'psa', 'kota', 'żwirek', 'smycz', 'obroża', 'saszetka', 'puszka', 'przysmak'
    ],

    # 8. Ubrania i Sport
    'ubrania' => [
      'koszulka', 'spodnie', 'skarpety', 'bielizna', 'buty', 'bluza', 'kurtka', 'igły', 'nici', 'guzik'
    ],
    'sport' => [
      'rower', 'piłka', 'mata', 'hantle', 'bidon', 'narty', 'plecak'
    ],

    # 9. Spożywcze (Reszta)
    'warzywa_owoce' => [
      'jabłko', 'banan', 'marchew', 'ziemniak', 'pomidor', 'ogórek', 'sałata', 'cebula', 'czosnek',
      'papryka', 'owoce', 'warzywa', 'cytryna', 'awokado', 'kapusta', 'pieczarki', 'truskawki',
      'borówki', 'bazylia', 'oregano', 'zioła', 'koperek', 'szczypiorek'
    ],
    'nabial' => [
      'mleko', 'ser', 'jogurt', 'masło', 'śmietana', 'twaróg', 'kefir', 'jajka',
      'margaryna', 'mozzarella', 'feta', 'parmezan'
    ],
    'pieczywo' => [
      'chleb', 'bułki', 'bagietka', 'rogalik', 'pączek', 'ciasto', 'tortilla', 'kajzerki'
    ],
    'mieso' => [
      'kurczak', 'szynka', 'kiełbasa', 'parówki', 'schab', 'wołowina', 'mięso', 'boczek',
      'ryba', 'łosoś', 'kabanosy', 'filet'
    ],
    'napoje' => [
      'woda', 'sok', 'cola', 'napój', 'piwo', 'wino', 'herbata', 'kawa', 'energetyk', 'pepsi', 'sprite'
    ],
    'slodycze' => [
      'czekolada', 'chipsy', 'batony', 'ciastka', 'miód', 'żelki', 'paluszki', 'orzeszki', 'lód w kostkach'
    ],
    'mrozonki' => [
      'lody', 'pizza', 'frytki', 'mrożonki', 'warzywa na patelnię'
    ]
  }

  def assign_category
    return if category.present? && category != 'inne'
    normalized_name = name.to_s.downcase
    found_category = 'inne'

    CATEGORIES_MAPPING.each do |cat_key, keywords|
      if keywords.any? { |keyword| normalized_name.include?(keyword) }
        found_category = cat_key
        break
      end
    end
    self.category = found_category
  end

  def human_category
    case category
    when 'wypieki' then '🍰 Pieczenie i Wypieki'
    when 'hobby' then '🎨 Hobby, Kultura i Biuro'
    when 'warzywa_owoce' then '🥦 Owoce i Warzywa'
    when 'nabial' then '🧀 Nabiał'
    when 'pieczywo' then '🥖 Pieczywo'
    when 'mieso' then '🍖 Mięso i Wędliny'
    when 'napoje' then '🥤 Napoje'
    when 'slodycze' then '🍫 Słodycze i Przekąski'
    when 'mrozonki' then '❄️ Mrożonki'
    when 'elektronika' then '🔌 Elektronika i RTV'
    when 'chemia' then '🧼 Chemia i Kosmetyki'
    when 'apteka' then '💊 Apteka i Zdrowie'
    when 'dom_ogrod' then '🛠️ Dom, Ogród i Narzędzia'
    when 'zwierzeta' then '🐶 Dla Zwierząt'
    when 'ubrania' then '👕 Odzież i Dodatki'
    when 'sport' then '⚽ Sport'
    else '📦 Pozostałe'
    end
  end
end