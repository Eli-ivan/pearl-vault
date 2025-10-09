class ApplicationController < ActionController::API
  before_action :authenticate_user!

  private

  def authenticate_user!
    api_key = request.headers['Authorization']&.gsub('Bearer ', '')
    @current_user = User.find_by(api_key: api_key)
    
    unless @current_user
      render json: { error: 'Invalid API key' }, status: :unauthorized
    end
  end

  def current_user
    @current_user
  end
end
