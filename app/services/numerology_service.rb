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

  def initialize(name, datetime)
    @name = name
    @datetime = datetime
  end

  def call
    calculate_numerology(@name, @datetime)
  end

  private

  def calculate_numerology(name, datetime)
    life_path = reduce([sum_digits(datetime.strftime('%d%m%Y'))])
    incarnation_key = reduce([sum_digits(datetime.strftime('%d%m'))])
    incarnation_key_negative = [(datetime.strftime('%d').to_i - datetime.strftime('%m').to_i).abs]
    destiny_number = reduce([sum_digits(datetime.strftime('%Y'))])
    soul_cycles = calculate_soul_cycles(datetime)
    family_cycles = calculate_family_cycles(datetime, soul_cycles)
    gift_number = reduce([(soul_cycles[0] - [0]).last])
    gift_conncting_number = reduce([datetime.strftime('%y').to_i])
    full_gift_number = reduce([gift_conncting_number.first + gift_number.first])
    full_gift_number_negative = reduce([(gift_conncting_number.first - gift_number.first).abs])
    full_shaman_age = [
      (soul_cycles.last - family_cycles.last).abs,
      soul_cycles.last + family_cycles.last
    ]
    incarnation_cross = reduce([life_path.first - incarnation_key.first])
    turning_points = calculate_turning_points(datetime)

    vovels = name.gsub(' ', '').downcase.gsub(/[^aeiou]/, '').chars
    consonants = name.gsub(' ', '').downcase.gsub(/[aeiou]/, '').chars
    classic_v = vovels.sum { |v| CLASSIC_NUMEROLOGY_MAP[v.to_sym] }
    classic_c = consonants.sum { |c| CLASSIC_NUMEROLOGY_MAP[c.to_sym] }
    chaldean_v = vovels.sum { |v| CHALDEAN_NUMEROLOGY_MAP[v.to_sym] }
    chaldean_c = consonants.sum { |c| CHALDEAN_NUMEROLOGY_MAP[c.to_sym] }

    {
      name:                      name,
      datetime:                  datetime, 
      life_path:                 life_path,
      incarnation_key:           incarnation_key,
      incarnation_key_negative:  incarnation_key_negative,
      destiny_number:            destiny_number,
      soul_cycles:               soul_cycles,
      family_cycles:             family_cycles,
      gift_number:               gift_number,
      gift_conncting_number:     gift_conncting_number,
      full_gift_number:          full_gift_number,
      full_gift_number_negative: full_gift_number_negative,
      full_shaman_age:           full_shaman_age,
      incarnation_cross:         incarnation_cross,
      turning_points:            turning_points,
      classic_numerology: {
        soul:        reduce([classic_v]),
        personality: reduce([classic_c]),
        expression:  reduce([classic_v + classic_c])
      },
      chaldean_numerology: {
        soul:        reduce([chaldean_v]),
        personality: reduce([chaldean_c]),
        expression:  reduce([chaldean_v + chaldean_c])
      }
    }
  end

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

  def calculate_soul_cycles(datetime)
    full_date = datetime.strftime('%d%m%Y%H%M')

    # 19.07.2023 po konsultacji z Marcinem
    # incarnation_key = datetime.strftime('%d%m').to_i
    # incarnation_key = reduce([incarnation_key]).last
    incarnation_key = datetime.strftime('%d%m').split('').map(&:to_i).sum
    incarnation_key = reduce([incarnation_key]).first

    first_cycles = []
    first_cycles[0] = incarnation_key + full_date[4].to_i
    (1..7).each do |i|
      # 19.07.2023 po konsultacji z Marcinem
      # first_cycles[i] = full_date[4+i].to_i == 0 ? 0 : first_cycles[i-1] + full_date[4+i].to_i
      first_cycles[i] = first_cycles[i-1] + full_date[4+i].to_i
    end

    second_cycels = []
    (0..3).each do |i|
      second_cycels[i] = first_cycles[i*2] + first_cycles[i*2+1] 
    end

    third_cycles = []
    (0..1).each do |i|
      third_cycles[i] = second_cycels[i*2] + second_cycels[i*2+1] 
    end

    fourth_cycle = third_cycles[0] + third_cycles[1]

    [first_cycles, second_cycels, third_cycles, fourth_cycle]
  end

  def calculate_family_cycles(datetime, soul_cycles)
    full_date = datetime.strftime('%d%m%Y%H%M')

    first_cycles = []
    (0..7).each do |i|
      first_cycles[i] = soul_cycles[0][i] + full_date[4+i].to_i
      # TODO: check if zeros
      # first_cycles[i] = full_date[4+i].to_i == 0 ? 0 : soul_cycles[0][i] + full_date[4+i].to_i
    end

    second_cycels = []
    (0..3).each do |i|
      second_cycels[i] = first_cycles[i*2] + first_cycles[i*2+1] 
    end

    third_cycles = []
    (0..1).each do |i|
      third_cycles[i] = second_cycels[i*2] + second_cycels[i*2+1] 
    end

    fourth_cycle = third_cycles[0] + third_cycles[1]

    [first_cycles, second_cycels, third_cycles, fourth_cycle]
  end

  def calculate_turning_points(date)
    life_path = date.strftime('%d%m%Y').split('').map(&:to_i).sum
    life_path = reduce([life_path])

    turning_points = []
    turning_points[0] = {
      age: 0,
      vibration: reduce([date.strftime('%d%m').split('').map(&:to_i).sum]) # suma dnia i miesiace
    }
    turning_points[1] = {
      age: 36 - life_path.last,
      vibration: reduce([date.strftime('%d%Y').split('').map(&:to_i).sum]) # suma dnia i roku
    }
    turning_points[2] = {
      age: turning_points[1][:age] + 9,
      vibration: reduce([(turning_points[0][:vibration].first + turning_points[1][:vibration].first)]) # suma 1. i 2. punktu
    }
    turning_points[3] = {
      age: turning_points[2][:age] + 9,
      vibration: reduce([date.strftime('%m%Y').split('').map(&:to_i).sum]) # suma miesiaca i roku
    }

    turning_points
  end
end
