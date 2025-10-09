class User < ApplicationRecord
  has_many :vaults, dependent: :destroy
  has_many :documents, dependent: :destroy
  has_many :memberships, dependent: :destroy
  has_many :accessible_vaults, through: :memberships, source: :vault

  before_create :generate_api_key

  private

  def generate_api_key
    self.api_key = SecureRandom.hex(32)
  end
end
