require 'rails_helper'

RSpec.describe 'Numerologies', type: :request do
  let(:user) { User.create!(email: 'owner@example.com', password: 'password123') }
  let(:other_user) { User.create!(email: 'other@example.com', password: 'password123') }
  let(:valid_params) do
    { numerology: { name: 'Łukasz Żółć', datetime: '1994-04-14T18:50', calculation_mode: 'cykl_formujacy' } }
  end

  def create_numerology(owner, name: 'Anna')
    owner.numerologies.create!(name: name, datetime: DateTime.new(1994, 4, 14, 18, 50, 0))
  end

  context 'when signed out' do
    it 'redirects to the sign-in page' do
      get root_path
      expect(response).to redirect_to(new_user_session_path)
    end
  end

  context 'when signed in' do
    before { sign_in user }

    it 'shows the form on the home page' do
      get root_path
      expect(response).to have_http_status(:ok)
    end

    it 'creates a calculation for a Polish name and shows the result' do
      expect { post numerologies_path, params: valid_params }.to change(user.numerologies, :count).by(1)

      follow_redirect!
      expect(response).to have_http_status(:ok)
      expect(response.body).to include('Łukasz Żółć', '<svg')
    end

    it 'rejects the personal day mode without a personal day date' do
      params = valid_params.deep_merge(numerology: { calculation_mode: 'dzien_osobisty' })

      expect { post numerologies_path, params: params }.not_to change(Numerology, :count)
      expect(response).to have_http_status(:unprocessable_entity)
    end

    it 'shows a calculation in the personal day mode' do
      numerology = user.numerologies.create!(
        name: 'Anna', datetime: DateTime.new(2000, 9, 29, 10, 0, 0),
        calculation_mode: 'dzien_osobisty', personal_day_datetime: DateTime.new(2025, 9, 29, 10, 0, 0)
      )

      get numerology_path(numerology)
      expect(response).to have_http_status(:ok)
    end

    it 'lists only own calculations' do
      create_numerology(user, name: 'Moje obliczenie')
      create_numerology(other_user, name: 'Cudze obliczenie')

      get numerologies_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include('Moje obliczenie')
      expect(response.body).not_to include('Cudze obliczenie')
    end

    describe "another user's calculation" do
      let!(:foreign) { create_numerology(other_user) }

      it 'cannot be shown' do
        get numerology_path(foreign)
        expect(response).to redirect_to(root_path)
      end

      it 'cannot be updated' do
        patch numerology_path(foreign), params: { numerology: { name: 'Zmienione' } }
        expect(foreign.reload.name).to eq('Anna')
      end

      it 'cannot be deleted' do
        expect { delete numerology_path(foreign) }.not_to change(Numerology, :count)
      end
    end

    it 'redirects for a calculation that does not exist' do
      get numerology_path(id: 0)
      expect(response).to redirect_to(root_path)
    end
  end
end

RSpec.describe 'Static pages', type: :request do
  it 'shows the privacy policy without signing in' do
    get privacy_policy_path
    expect(response).to have_http_status(:ok)
  end
end
