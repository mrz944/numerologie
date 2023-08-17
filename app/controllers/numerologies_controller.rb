class NumerologiesController < ApplicationController
  before_action :set_numerology, only: %i[ show edit update destroy ]

  # GET /numerologies or /numerologies.json
  def index
    @numerologies = Numerology.all
  end

  # GET /numerologies/1 or /numerologies/1.json
  def show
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
    datetime = numerology_params[:datetime]
    numerology = NumerologyService.new(datetime).call
    svg = SvgGeneratorService.new(numerology).call
    send_data svg, type: 'image/svg+xml', disposition: 'inline'


    # @numerology = Numerology.new(numerology_params)

    # respond_to do |format|
    #   if @numerology.save
    #     format.html { redirect_to numerology_url(@numerology), notice: "Numerology was successfully created." }
    #     format.json { render :show, status: :created, location: @numerology }
    #   else
    #     format.html { render :new, status: :unprocessable_entity }
    #     format.json { render json: @numerology.errors, status: :unprocessable_entity }
    #   end
    # end
  end

  # PATCH/PUT /numerologies/1 or /numerologies/1.json
  def update
    respond_to do |format|
      if @numerology.update(numerology_params)
        format.html { redirect_to numerology_url(@numerology), notice: "Numerology was successfully updated." }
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
      format.html { redirect_to numerologies_url, notice: "Numerology was successfully destroyed." }
      format.json { head :no_content }
    end
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_numerology
      @numerology = Numerology.find(params[:id])
    end

    # Only allow a list of trusted parameters through.
    def numerology_params
      params.require(:numerology).permit(:name, :datetime)
    end
end
