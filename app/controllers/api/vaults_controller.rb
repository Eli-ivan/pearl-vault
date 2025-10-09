class Api::VaultsController < ApplicationController
  before_action :set_vault, only: [:show, :update, :destroy]

  def index
    @vaults = current_user.vaults
    render json: { vaults: @vaults }
  end

  def show
    if can_access_vault?(@vault)
      render json: { vault: @vault }
    else
      render json: { error: 'Access denied' }, status: :forbidden
    end
  end

  def create
    @vault = current_user.vaults.build(vault_params)
    
    if @vault.save
      render json: { vault: @vault }, status: :created
    else
      render json: { errors: @vault.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def update
    if @vault.user == current_user
      if @vault.update(vault_params)
        render json: { vault: @vault }
      else
        render json: { errors: @vault.errors.full_messages }, status: :unprocessable_entity
      end
    else
      render json: { error: 'Only vault owner can update' }, status: :forbidden
    end
  end

  def destroy
    if @vault.user == current_user
      @vault.destroy
      head :no_content
    else
      render json: { error: 'Only vault owner can delete' }, status: :forbidden
    end
  end

  private

  def set_vault
    @vault = Vault.find(params[:id])
  end

  def vault_params
    params.require(:vault).permit(:name, :description)
  end

  def can_access_vault?(vault)
    vault.user == current_user || current_user.accessible_vaults.include?(vault)
  end
end
