class NumerologyService
  def initialize(datetime)
    @datetime = datetime
  end

  def call
    date = DateTime.parse(@datetime)

    numerology = calculate_numerology(date)

    {
      date:                  date, 
      life_path:             numerology[:life_path],
      incarnation_key:       numerology[:incarnation_key],
      destiny_number:        numerology[:destiny_number],
      soul_cycles:           numerology[:soul_cycles],
      family_cycles:         numerology[:family_cycles],
      gift_number:           numerology[:gift_number],
      gift_conncting_number: numerology[:gift_conncting_number],
      full_gift_number:      numerology[:full_gift_number],
      full_shaman_age:       numerology[:full_shaman_age],
      incarnation_cross:     numerology[:incarnation_cross],
      turning_points:        numerology[:turning_points]
    }
  end

  private

  def calculate_numerology(date)
    date = DateTime.parse(datetime)

    # droga zycia
    life_path = date.strftime('%d%m%Y').split('').map(&:to_i).sum
    life_path = reduce([life_path])

    # klucz wcielenia - suma dnia i miesiaca
    incarnation_key = date.strftime('%d%m').split('').map(&:to_i).sum
    incarnation_key = reduce([incarnation_key])

    # liczba przeznaczenia
    destiny_number = date.strftime('%Y').split('').map(&:to_i).sum
    destiny_number = reduce([destiny_number])

    # cykle duszy
    soul_cycles = calculate_soul_cycles(date)

    # cykle rodu
    family_cycles = calculate_family_cycles(date, soul_cycles)

    # liczba daru
    gift_number = (soul_cycles[0] - [0]).last
    gift_number = reduce([gift_number])

    # liczba laczaca dary
    gift_conncting_number = date.strftime('%y').to_i
    gift_conncting_number = reduce([gift_conncting_number])

    # pelna liczba daru
    full_gift_number = gift_conncting_number.first + gift_number.first
    full_gift_number = reduce([full_gift_number])

    # pelny wiek szamanski
    full_shaman_age = []
    full_shaman_age[0] = (soul_cycles.last - family_cycles.last).abs
    full_shaman_age[1] = soul_cycles.last + family_cycles.last

    # krzyz wcielenia
    incarnation_cross = life_path.first + incarnation_key.first
    incarnation_cross = reduce([incarnation_cross])

    # punkty zwrotne
    turning_points = calculate_turning_points(date)

    {
        date:                  date, 
        life_path:             life_path,
        incarnation_key:       incarnation_key,
        destiny_number:        destiny_number,
        soul_cycles:           soul_cycles,
        family_cycles:         family_cycles,
        gift_number:           gift_number,
        gift_conncting_number: gift_conncting_number,
        full_gift_number:      full_gift_number,
        full_shaman_age:       full_shaman_age,
        incarnation_cross:     incarnation_cross,
        turning_points:        turning_points
    }
  end

  def reduced?(array)
    number = array.last

    if number < 10 || ([11, 22, 33, 44, 55, 66, 77, 88, 99].include?(number))
        true
    else
        false
    end
  end

  def reduce(array)
    return array if reduced?(array)

    array << array.last.to_s.split('').map(&:to_i).sum
    reduce(array)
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
