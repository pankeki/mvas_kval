module Admin
  class MedicationsController < ApplicationController
    before_action :authenticate_user!
    before_action :require_admin
    before_action :set_medication, only: [:show, :edit, :update, :destroy]

    def index
      @medications = Medication.order(:name)
    end

    def show
    end

    def new
      @medication = Medication.new
    end

    def create
      @medication = Medication.new(medication_params)

      if @medication.save
        redirect_to admin_medication_path(@medication),
                    notice: "Medikaments veiksmīgi pievienots."
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit
    end

    def update
      if @medication.update(medication_params)
        redirect_to admin_medication_path(@medication),
                    notice: "Medikaments veiksmīgi atjaunināts."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      if @medication.destroy
        redirect_to admin_medications_path,
                    notice: "Medikaments veiksmīgi dzēsts."
      else
        redirect_to admin_medication_path(@medication),
                    alert: "Medikamentu nevar dzēst, jo tas tiek izmantots medikamentu kursos."
      end
    end

    private

    def set_medication
      @medication = Medication.find(params[:id])
    end

    def medication_params
      params.require(:medication).permit(:name, :description)
    end

    def require_admin
      unless current_user&.admin?
        redirect_to root_path,
                    alert: "Tev nav piekļuves administratora sadaļai!"
      end
    end
  end
end