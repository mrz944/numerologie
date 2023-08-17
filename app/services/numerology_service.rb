class NumerologyService
  SPECIAL_NUMBERS = [11, 22, 33, 44, 55, 66, 77, 88, 99].freeze

  def initialize(datetime)
    @datetime = datetime
  end

  def call
    numerology = calculate_numerology(@datetime)

    {
      datetime:                  @datetime,
      life_path:                 numerology[:life_path],
      incarnation_key:           numerology[:incarnation_key],
      incarnation_key_negative:  numerology[:incarnation_key_negative],
      destiny_number:            numerology[:destiny_number],
      soul_cycles:               numerology[:soul_cycles],
      family_cycles:             numerology[:family_cycles],
      gift_number:               numerology[:gift_number],
      gift_conncting_number:     numerology[:gift_conncting_number],
      full_gift_number:          numerology[:full_gift_number],
      full_gift_number_negative: numerology[:full_gift_number_negative],
      full_shaman_age:           numerology[:full_shaman_age],
      incarnation_cross:         numerology[:incarnation_cross],
      turning_points:            numerology[:turning_points]
    }
  end

  private

  def calculate_numerology(datetime)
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

    {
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
      turning_points:            turning_points
    }
  end

  def reduced?(array)
    number = array.last
    number < 10 || SPECIAL_NUMBERS.include?(number)
  end

  def reduce(array)
    return array if reduced?(array)

    array << sum_digits(array.last.to_s)
    reduce(array)
  end

  def sum_digits(number)
    number.to_s.split('').map(&:to_i).sum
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
