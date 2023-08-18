class SvgGeneratorService
  require 'nokogiri'

  def initialize(numerology)
    @numerology = numerology
  end

  def call
    svg = Nokogiri::XML(File.open(Rails.root.join('app', 'templates', 'numerology.svg')))
    populate_svg(svg)
    svg.to_xml
  end

  private

  def populate_svg(svg)
    # datetime
    svg.at_css('g#date>#day>tspan').content = @numerology[:datetime].strftime('%d')
    svg.at_css('g#date>#month>tspan').content = @numerology[:datetime].strftime('%m')
    svg.at_css('g#date>#year>tspan').content = @numerology[:datetime].strftime('%Y')
    svg.at_css('g#date>#hour>tspan').content = @numerology[:datetime].strftime('%H')
    svg.at_css('g#date>#minutes>tspan').content = @numerology[:datetime].strftime('%M')

    # full shaman age
    svg.at_css('g#full_shaman_age>#incarnation_cross>tspan').content = @numerology[:incarnation_cross][0]
    svg.at_css('g#full_shaman_age>#life_path>tspan').content = @numerology[:life_path][0]
    svg.at_css('g#full_shaman_age>#full_shaman_age_2>tspan').content = @numerology[:full_shaman_age][1]
    svg.at_css('g#full_shaman_age>#full_shaman_age_1>tspan').content = @numerology[:full_shaman_age][0]
    svg.at_css('g#full_shaman_age>#full_gift_number>tspan').content = @numerology[:full_gift_number][0]
    svg.at_css('g#full_shaman_age>#full_gift_number_negative>tspan').content = @numerology[:full_gift_number_negative][0]

    # incarnation key
    svg.at_css('text#incarnation_key>tspan').content = @numerology[:incarnation_key][0]
    svg.at_css('text#incarnation_key_negative>tspan').content = @numerology[:incarnation_key_negative][0]

    # soul cycles
    (0..7).each do |i|
      svg.at_css("g#soul_cycles>#first_cycle>##{i+1}>tspan").content = @numerology[:soul_cycles][0][i]
    end
    (0..3).each do |i|
      svg.at_css("g#soul_cycles>#second_cycle>##{i+1}>tspan").content = @numerology[:soul_cycles][1][i]
    end
    svg.at_css('g#soul_cycles>#third_cycle>#1>tspan').content = @numerology[:soul_cycles][2][0]
    svg.at_css('g#soul_cycles>#third_cycle>#2>tspan').content = @numerology[:soul_cycles][2][1]
    svg.at_css('g#soul_cycles>#fourth_cycle>tspan').content = @numerology[:soul_cycles][3]

    # family cycles
    (0..7).each do |i|
      svg.at_css("g#family_cycles>#first_cycle>##{i+1}>tspan").content = @numerology[:family_cycles][0][i]
    end
    (0..3).each do |i|
      svg.at_css("g#family_cycles>#second_cycle>##{i+1}>tspan").content = @numerology[:family_cycles][1][i]
    end
    svg.at_css('g#family_cycles>#third_cycle>#1>tspan').content = @numerology[:family_cycles][2][0]
    svg.at_css('g#family_cycles>#third_cycle>#2>tspan').content = @numerology[:family_cycles][2][1]
    svg.at_css('g#family_cycles>#fourth_cycle>tspan').content = @numerology[:family_cycles][3]

    svg.at_css('text#name>tspan').content = @numerology[:name]
    svg.at_css('text#classic_soul>tspan').content = @numerology[:classic_numerology][:soul]
    svg.at_css('text#classic_personality>tspan').content = @numerology[:classic_numerology][:personality]
    svg.at_css('text#classic_expression>tspan').content = @numerology[:classic_numerology][:expression]
    svg.at_css('text#chaldean_soul>tspan').content = @numerology[:chaldean_numerology][:soul]
    svg.at_css('text#chaldean_personality>tspan').content = @numerology[:chaldean_numerology][:personality]
    svg.at_css('text#chaldean_expression>tspan').content = @numerology[:chaldean_numerology][:expression]
  end
end
