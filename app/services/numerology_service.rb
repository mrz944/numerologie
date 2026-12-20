class NumerologyService
  MASTER_NUMBERS = [11, 22, 33, 44, 55, 66, 77, 88, 99].freeze

  CLASSIC_NUMEROLOGY_MAP = {
      a: 1, b: 2, c: 3, d: 4, e: 5, f: 6, g: 7, h: 8, i: 9,
      j: 1, k: 2, l: 3, m: 4, n: 5, o: 6, p: 7, q: 8, r: 9,
      s: 1, t: 2, u: 3, v: 4, w: 5, x: 6, y: 7, z: 8
    }.freeze

    CHALDEAN_NUMEROLOGY_MAP = {
      a: 1, b: 2, c: 3, d: 4, e: 5, u: 6, o: 7, f: 8,
      i: 1, k: 2, g: 3, m: 4, h: 5, v: 6, z: 7, p: 8,
      j: 1, r: 2, l: 3, t: 4, n: 5, w: 6,
      q: 1,       s: 3,       x: 5,
      y: 1
    }.freeze

  def initialize(
    name,
    datetime,
    graph_type=:primal_matrix,
    calculation_mode='cykl_formujacy',
    personal_day_datetime=nil
  )
    @name = name
    @datetime = datetime
    @graph_type = graph_type
    @calculation_mode = calculation_mode
    @personal_day_datetime = personal_day_datetime
  end

  def call
    {
      name:                      @name,
      datetime:                  @datetime, 
      life_path:                 life_path,
      incarnation_key:           incarnation_key,
      incarnation_key_negative:  incarnation_key_negative,
      destiny_number:            destiny_number,
      soul_cycles:               soul_cycles,
      family_cycles:             family_cycles,
      gift_number:               gift_number,
      gift_connecting_number:    gift_connecting_number,
      full_gift_number:          full_gift_number,
      full_gift_number_negative: full_gift_number_negative,
      full_shaman_age:           full_shaman_age,
      incarnation_cross:         incarnation_cross,
      turning_points:            turning_points,
      classic_numerology:        numerology_values(CLASSIC_NUMEROLOGY_MAP),
      chaldean_numerology:       numerology_values(CHALDEAN_NUMEROLOGY_MAP)
    }
  end

  private

  def reduced?(number)
    number < 10 || MASTER_NUMBERS.include?(number)
  end

  def reduce(numbers)
    return numbers if reduced?(numbers.last)

    numbers << numbers.last.digits.sum
    reduce(numbers)
  end

  def sum_digits(number)
    number.to_s.chars.map(&:to_i).sum
  end

  def calculate_cycles(cycle_type)
    full_date = @datetime.strftime('%d%m%Y%H%M')

    first_cycles = []

    case @graph_type
    when :primal_matrix # pierwotna matryca stworzenia
      first_cycles[0] = (cycle_type == :soul ? incarnation_key.first : incarnation_key_negative.first) + full_date[4].to_i
      (1..7).each do |i|
        first_cycles[i] = first_cycles[i-1] + full_date[4+i].to_i
      end
    when :circle_mechanics # mechanika kola
      first_cycles[0] = (cycle_type == :soul ? incarnation_key.first : soul_cycles[0][0]) + full_date[4].to_i
      (1..7).each do |i|
        first_cycles[i] = (cycle_type == :soul ? first_cycles[i-1] : soul_cycles[0][i]) + full_date[4+i].to_i
      end
    end

    second_cycles = calculate_sub_cycles(first_cycles, 0..3)
    third_cycles = calculate_sub_cycles(second_cycles, 0..1)
    fourth_cycle = third_cycles[0] + third_cycles[1]

    [first_cycles, second_cycles, third_cycles, fourth_cycle]
  end

  def calculate_sub_cycles(cycles, range)
    sub_cycles = []
    range.each do |i|
      sub_cycles[i] = cycles[i*2] + cycles[i*2+1] 
    end
    sub_cycles
  end

  def calculate_turning_points
    turning_points = []
    turning_points[0] = {
      age: 0,
      vibration: reduce([sum_digits(@datetime.strftime('%d%m'))])
    }
    turning_points[1] = {
      age: 36 - life_path.last,
      vibration: reduce([sum_digits(@datetime.strftime('%d%Y'))])
    }
    turning_points[2] = {
      age: turning_points[1][:age] + 9,
      vibration: reduce([(turning_points[0][:vibration].first + turning_points[1][:vibration].first)])
    }
    turning_points[3] = {
      age: turning_points[2][:age] + 9,
      vibration: reduce([sum_digits(@datetime.strftime('%m%Y'))])
    }

    turning_points
  end

  def calculate_letters(letter_type)
    normalized_name.gsub(letter_type == :vowels ? /[^aeiou]/ : /[aeiou]/, '').chars
  end

  # Tabele liter znają tylko a-z: polskie litery zamieniamy na odpowiedniki
  # (ł -> l, ż -> z, ...), a pozostałe znaki (spacje, myślniki, cyfry) pomijamy.
  def normalized_name
    @normalized_name ||= ActiveSupport::Inflector.transliterate(@name.to_s).downcase.gsub(/[^a-z]/, '')
  end

  def numerology_values(numerology_map)
    vowels, consonants = calculate_letters(:vowels), calculate_letters(:consonants)
    v = vowels.sum { |v| numerology_map[v.to_sym] }
    c = consonants.sum { |c| numerology_map[c.to_sym] }

    {
      soul: reduce([v]),
      personality: reduce([c]),
      goal: reduce([v + c])
    }
  end

  def life_path
    @life_path ||= reduce([sum_digits(@datetime.strftime('%d%m%Y'))])
  end

  # ALTERNATYWA (w toku, od 07.2025): tryb 'dzien_osobisty' to eksperymentalny,
  # alternatywny sposób liczenia klucza inkarnacji. Domyślny i sprawdzony jest
  # 'cykl_formujacy'. Wzór nie został jeszcze potwierdzony:
  # - sumowane są pierwsze (NIESKRÓCONE) elementy redukcji (`.first`), np. 29.09
  #   daje 20 + 20 = 40 zamiast 2 + 2 = 4; jeśli zamysłem była suma wartości
  #   skróconych, należy użyć `.last`,
  # - przy dużym kluczu `incarnation_cross` może wyjść ujemny.
  # Zobacz README, sekcja "Prace w toku".
  def incarnation_key
    @incarnation_key ||= if @calculation_mode == 'dzien_osobisty' && @personal_day_datetime.present?
      # ALTERNATYWA: suma klucza z dnia osobistego i klucza z daty cyklu formującego
      personal_day_values = reduce([sum_digits(@personal_day_datetime.strftime('%d%m'))])
      cykl_formujacy_values = reduce([sum_digits(@datetime.strftime('%d%m'))])
      reduce([personal_day_values.first + cykl_formujacy_values.first])
    else
      # Domyślnie (cykl_formujacy): suma cyfr DDMM
      reduce([sum_digits(@datetime.strftime('%d%m'))])
    end
  end

  def incarnation_key_negative
    @incarnation_key_negative ||= if @calculation_mode == 'dzien_osobisty' && @personal_day_datetime.present?
      # ALTERNATYWA: różnica dnia i miesiąca liczona tylko z daty dnia osobistego
      # (do potwierdzenia, czy data cyklu formującego nie powinna tu wpływać)
      [(@personal_day_datetime.strftime('%d').to_i - @personal_day_datetime.strftime('%m').to_i).abs]
    else
      # Domyślnie (cykl_formujacy): |dzień - miesiąc|
      [(@datetime.strftime('%d').to_i - @datetime.strftime('%m').to_i).abs]
    end
  end

  def destiny_number
    @destiny_number ||= reduce([sum_digits(@datetime.strftime('%Y'))])
  end

  def soul_cycles
    @soul_cycles ||= calculate_cycles(:soul)
  end

  def family_cycles
    @family_cycles ||= calculate_cycles(:family)
  end

  def gift_number
    @gift_number ||= reduce([(soul_cycles[0] - [0]).last])
  end

  def gift_connecting_number
    @gift_connecting_number ||= reduce([@datetime.strftime('%y').to_i])
  end

  def full_gift_number
    @full_gift_number ||= reduce([gift_connecting_number.first + gift_number.first])
  end

  def full_gift_number_negative
    @full_gift_number_negative ||= reduce([(gift_connecting_number.first - gift_number.first).abs])
  end

  def full_shaman_age
    @full_shaman_age ||= [(soul_cycles.last - family_cycles.last).abs, soul_cycles.last + family_cycles.last]
  end

  def incarnation_cross
    @incarnation_cross ||= reduce([life_path.first - incarnation_key.first])
  end

  def turning_points
    @turning_points ||= calculate_turning_points
  end
end


# zmieniamy incarnation cross na  "aspekt ujemny drogi zycia"
# incarnation_key_negative + cyfry roku 
# 10 + 1 + 9 + 9 + 4 = 33

#PWS - zupełnie coś innego
# to co do tej pory doj
