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
    svg.at_css('text#day>tspan').content = @numerology[:datetime].strftime('%d')
    svg.at_css('text#month>tspan').content = @numerology[:datetime].strftime('%m')
    svg.at_css('text#year>tspan').content = @numerology[:datetime].strftime('%Y')
    svg.at_css('text#hour>tspan').content = @numerology[:datetime].strftime('%H')
    svg.at_css('text#minutes>tspan').content = @numerology[:datetime].strftime('%M')

    # incarnation key
    svg.at_css('text#incarnation_key>tspan').content = @numerology[:incarnation_key][0]
    svg.at_css('text#incarnation_key_negative>tspan').content = @numerology[:incarnation_key_negative][0]

    # soul cycles
    (0..7).each do |i|
      svg.at_css("text#soul_cycle_1_#{i+1}>tspan").content = @numerology[:soul_cycles][0][i]
    end
    (0..3).each do |i|
      svg.at_css("text#soul_cycle_2_#{i+1}>tspan").content = @numerology[:soul_cycles][1][i]
    end
    svg.at_css("text#soul_cycle_3_1>tspan").content = @numerology[:soul_cycles][2][0]
    svg.at_css("text#soul_cycle_3_2>tspan").content = @numerology[:soul_cycles][2][1]
    svg.at_css("text#soul_cycle_4>tspan").content = @numerology[:soul_cycles][3]

    # family cycles
    (0..7).each do |i|
      svg.at_css("text#family_cycle_1_#{i+1}>tspan").content = @numerology[:family_cycles][0][i]
    end
    (0..3).each do |i|
      svg.at_css("text#family_cycle_2_#{i+1}>tspan").content = @numerology[:family_cycles][1][i]
    end
    svg.at_css("text#family_cycle_3_1>tspan").content = @numerology[:family_cycles][2][0]
    svg.at_css("text#family_cycle_3_2>tspan").content = @numerology[:family_cycles][2][1]
    svg.at_css("text#family_cycle_4>tspan").content = @numerology[:family_cycles][3]
  end
end
