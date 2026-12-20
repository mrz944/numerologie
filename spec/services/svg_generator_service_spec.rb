require 'rails_helper'

RSpec.describe SvgGeneratorService do
  let(:datetime) { DateTime.new(1994, 4, 14, 18, 50, 0) }
  let(:data) { NumerologyService.new('Marcin Zadka', datetime).call }
  let(:svg) { Nokogiri::XML(described_class.new(data).call) }

  def field(id)
    svg.at_css("text##{id}>tspan").content
  end

  it 'fills in the date and time' do
    expect(%w[day month year hour minutes].map { |id| field(id) }).to eq(%w[14 04 1994 18 50])
  end

  it 'fills in the incarnation keys' do
    expect(field('incarnation_key')).to eq('9')
    expect(field('incarnation_key_negative')).to eq('10')
  end

  it 'fills in the whole soul cycle pyramid' do
    level1 = (1..8).map { |i| field("soul_cycle_1_#{i}") }
    level2 = (1..4).map { |i| field("soul_cycle_2_#{i}") }

    expect(level1).to eq(%w[10 19 28 32 33 41 46 46])
    expect(level2).to eq(%w[29 60 74 92])
    expect([field('soul_cycle_3_1'), field('soul_cycle_3_2'), field('soul_cycle_4')]).to eq(%w[89 166 255])
  end

  it 'fills in the whole family cycle pyramid' do
    level1 = (1..8).map { |i| field("family_cycle_1_#{i}") }

    expect(level1).to eq(%w[11 20 29 33 34 42 47 47])
    expect(field('family_cycle_4')).to eq('263')
  end
end
