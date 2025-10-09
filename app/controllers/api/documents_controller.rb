class Api::DocumentsController < ApplicationController
  before_action :set_document, only: [:show, :update, :destroy]

  def index
    vault_id = params[:vault_id]
    if vault_id
      vault = Vault.find(vault_id)
      if can_access_vault?(vault)
        @documents = vault.documents
      else
        render json: { error: 'Access denied' }, status: :forbidden
        return
      end
    else
      # Get documents from all accessible vaults
      accessible_vault_ids = current_user.vaults.pluck(:id) + current_user.accessible_vaults.pluck(:id)
      @documents = Document.where(vault_id: accessible_vault_ids)
    end

    # Apply search filter if provided
    if params[:search].present?
      @documents = @documents.where("title ILIKE ? OR content ILIKE ?", 
                                   "%#{params[:search]}%", "%#{params[:search]}%")
    end

    render json: { documents: @documents }
  end

  def show
    if can_access_vault?(@document.vault)
      render json: { document: @document }
    else
      render json: { error: 'Access denied' }, status: :forbidden
    end
  end

  def create
    vault = Vault.find(params[:vault_id])
    
    if can_access_vault?(vault)
      @document = vault.documents.build(document_params)
      @document.user = current_user
      
      if @document.save
        render json: { document: @document }, status: :created
      else
        render json: { errors: @document.errors.full_messages }, status: :unprocessable_entity
      end
    else
      render json: { error: 'Access denied' }, status: :forbidden
    end
  end

  def update
    if can_access_vault?(@document.vault)
      if @document.update(document_params)
        render json: { document: @document }
      else
        render json: { errors: @document.errors.full_messages }, status: :unprocessable_entity
      end
    else
      render json: { error: 'Access denied' }, status: :forbidden
    end
  end

  def destroy
    if can_access_vault?(@document.vault)
      @document.destroy
      head :no_content
    else
      render json: { error: 'Access denied' }, status: :forbidden
    end
  end

  private

  def set_document
    @document = Document.find(params[:id])
  end

  def document_params
    params.require(:document).permit(:title, :content)
  end

  def can_access_vault?(vault)
    vault.user == current_user || current_user.accessible_vaults.include?(vault)
  end
end
