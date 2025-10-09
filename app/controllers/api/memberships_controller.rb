class Api::MembershipsController < ApplicationController
  before_action :set_membership, only: [:show, :update, :destroy]

  def index
    @memberships = current_user.memberships.includes(:vault)
    render json: { memberships: @memberships }
  end

  def show
    if @membership.user == current_user
      render json: { membership: @membership }
    else
      render json: { error: 'Access denied' }, status: :forbidden
    end
  end

  def create
    vault = Vault.find(params[:vault_id])
    
    # Only vault owner can add members
    if vault.user == current_user
      @membership = vault.memberships.build(membership_params)
      @membership.user = User.find_by(email: params[:user_email])
      
      if @membership.user.nil?
        render json: { error: 'User not found' }, status: :not_found
        return
      end
      
      if @membership.save
        render json: { membership: @membership }, status: :created
      else
        render json: { errors: @membership.errors.full_messages }, status: :unprocessable_entity
      end
    else
      render json: { error: 'Only vault owner can add members' }, status: :forbidden
    end
  end

  def update
    if @membership.user == current_user
      if @membership.update(membership_params)
        render json: { membership: @membership }
      else
        render json: { errors: @membership.errors.full_messages }, status: :unprocessable_entity
      end
    else
      render json: { error: 'Access denied' }, status: :forbidden
    end
  end

  def destroy
    if @membership.user == current_user
      @membership.destroy
      head :no_content
    else
      render json: { error: 'Access denied' }, status: :forbidden
    end
  end

  private

  def set_membership
    @membership = Membership.find(params[:id])
  end

  def membership_params
    params.require(:membership).permit(:role)
  end
end
