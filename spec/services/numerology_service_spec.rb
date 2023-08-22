require 'rails_helper'

RSpec.describe NumerologyService do
  let(:datetime) { DateTime.new(1994, 4, 14, 18, 50, 0) }
  let(:name) { 'Marcin Zadka' }
  let(:result) { NumerologyService.new(name, datetime).call }

  describe '#call' do
    it 'returns a hash with correct keys' do
      expect(result).to be_a(Hash)
      expect(result.keys).to include(:name, :datetime, :life_path, :incarnation_key, :incarnation_key_negative, :destiny_number, :soul_cycles, :family_cycles, :gift_number, :gift_connecting_number, :full_gift_number, :full_gift_number_negative, :full_shaman_age, :incarnation_cross, :turning_points, :classic_numerology, :chaldean_numerology)
    end
  end

  describe '#life_path' do
    it 'returns the correct life path' do
      expect(result[:life_path]).to eq([32, 5])
    end
  end

  describe '#incarnation_key' do
    it 'returns the correct incarnation key' do
      expect(result[:incarnation_key]).to eq([9])
    end
  end

  describe '#incarnation_key_negative' do
    it 'returns the correct incarnation key negative' do
      
      expect(result[:incarnation_key_negative]).to eq([10])
    end
  end

  describe '#destiny_number' do
    it 'returns the correct destiny number' do
      expect(result[:destiny_number]).to eq([23, 5])
    end
  end

  describe '#soul_cycles' do
    it 'returns the correct soul cycles' do
      expect(result[:soul_cycles]).to eq([[10, 19, 28, 32, 33, 41, 46, 46], [29, 60, 74, 92], [89, 166], 255])
    end
  end

  describe '#family_cycles' do
    it 'returns the correct family cycles' do
      expect(result[:family_cycles]).to eq([[11, 28, 37, 36, 34, 49, 51, 46], [39, 73, 83, 97], [112, 180], 292])
    end
  end

  describe '#gift_number' do
    it 'returns the correct gift number' do
      expect(result[:gift_number]).to eq([46, 10, 1])
    end
  end

  describe '#gift_connecting_number' do
    it 'returns the correct gift connecting number' do
      expect(result[:gift_connecting_number]).to eq([94, 13, 4])
    end
  end

  describe '#full_gift_number' do
    it 'returns the correct full gift number' do
      expect(result[:full_gift_number]).to eq([140, 5])
    end
  end

  describe '#full_gift_number_negative' do
    it 'returns the correct full gift number negative' do
      expect(result[:full_gift_number_negative]).to eq([48, 12, 3])
    end
  end

  describe '#full_shaman_age' do
    it 'returns the correct full shaman age' do
      expect(result[:full_shaman_age]).to eq([37, 547])
    end
  end

  describe '#incarnation_cross' do
    it 'returns the correct incarnation cross' do
      expect(result[:incarnation_cross]).to eq([23, 5])
    end
  end

  describe '#turning_points' do
    it 'returns the correct turning points' do
      expect(result[:turning_points]).to eq([{:age=>0, :vibration=>[9]}, {:age=>31, :vibration=>[28, 10, 1]}, {:age=>40, :vibration=>[37, 10, 1]}, {:age=>49, :vibration=>[27, 9]}])
    end
  end

  describe '#classic_numerology' do
    it 'returns the correct classic numerology' do
      expect(result[:classic_numerology]).to eq({soul: [12, 3], personality: [35, 8], expression: [47, 11]})
    end
  end

  describe '#chaldean_numerology' do
    it 'returns the correct chaldean numerology' do
      expect(result[:chaldean_numerology]).to eq({soul: [4], personality: [27, 9], expression: [31, 4]})
    end
  end
end

