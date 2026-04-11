class AvailabilitiesController < ApplicationController
  before_action :set_availability, only: %i[edit update destroy]

  def index
    authorize Availability
    @availabilities = policy_scope(Availability).order(:day_of_week)
    @availability = current_user.availabilities.build
  end

  def create
    @availability = current_user.availabilities.build(availability_params)
    authorize @availability

    if @availability.save
      redirect_to availabilities_path, notice: "Horário adicionado."
    else
      @availabilities = policy_scope(Availability).order(:day_of_week)
      render :index, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @availability.update(availability_params)
      redirect_to availabilities_path, notice: "Horário atualizado."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @availability.destroy
    redirect_to availabilities_path, notice: "Horário removido."
  end

  private

  def set_availability
    @availability = current_user.availabilities.find(params[:id])
    authorize @availability
  end

  def availability_params
    params.require(:availability).permit(:day_of_week, :start_time, :end_time, :active)
  end
end
