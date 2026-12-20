class NumerologiesController < ApplicationController
  before_action :set_numerology, only: [:show, :edit, :update, :destroy]

  # GET /numerologies or /numerologies.json
  def index
    @numerologies = current_user.numerologies.order(created_at: :desc)
  end

  # GET /numerologies/1 or /numerologies/1.json
  def show
    @numerology_data = NumerologyService.new(
      @numerology.name, 
      @numerology.datetime, 
      :primal_matrix,
      @numerology.calculation_mode,
      @numerology.personal_day_datetime
    ).call
    @svg = SvgGeneratorService.new(@numerology_data).call
  end

  # GET /numerologies/new
  def new
    @numerology = Numerology.new
  end

  # GET /numerologies/1/edit
  def edit
  end

  # POST /numerologies or /numerologies.json
  def create
    @numerology = current_user.numerologies.build(numerology_params)

    respond_to do |format|
      if @numerology.save
        format.html { redirect_to numerology_url(@numerology), notice: "Pomyślnie wykonano obliczenia." }
        format.json { render :show, status: :created, location: @numerology }
      else
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @numerology.errors, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /numerologies/1 or /numerologies/1.json
  def update
    respond_to do |format|
      if @numerology.update(numerology_params)
        format.html { redirect_to numerology_url(@numerology), notice: "Pomyślnie zaktualizowano obliczenia." }
        format.json { render :show, status: :ok, location: @numerology }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @numerology.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /numerologies/1 or /numerologies/1.json
  def destroy
    @numerology.destroy

    respond_to do |format|
      format.html { redirect_to numerologies_url, notice: "Obliczenia zostały usunięte." }
      format.json { head :no_content }
    end
  end

  private

  # Szukamy tylko wśród obliczeń zalogowanego użytkownika: cudzy rekord
  # traktujemy tak samo jak nieistniejący.
  def set_numerology
    @numerology = current_user.numerologies.find_by(id: params[:id])
    redirect_to root_path, alert: 'Nie masz dostępu do tego obliczenia.' unless @numerology
  end

  def numerology_params
    params.require(:numerology).permit(:name, :datetime, :calculation_mode, :personal_day_datetime)
  end
end
