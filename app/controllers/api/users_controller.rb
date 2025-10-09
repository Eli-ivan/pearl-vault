class Api::UsersController < ApplicationController
  skip_before_action :authenticate_user!, only: [:create]

  def create
    @user = User.new(user_params)
    
    if @user.save
      render json: { 
        user: { 
          id: @user.id, 
          email: @user.email, 
          api_key: @user.api_key 
        } 
      }, status: :created
    else
      render json: { errors: @user.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def show
    render json: { 
      user: { 
        id: current_user.id, 
        email: current_user.email, 
        api_key: current_user.api_key 
      } 
    }
  end

  def update
    if current_user.update(user_params)
      render json: { 
        user: { 
          id: current_user.id, 
          email: current_user.email, 
          api_key: current_user.api_key 
        } 
      }
    else
      render json: { errors: current_user.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def destroy
    current_user.destroy
    head :no_content
  end

  private

  def user_params
    params.require(:user).permit(:email)
  end
end
