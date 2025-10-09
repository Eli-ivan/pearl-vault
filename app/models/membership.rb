class Membership < ApplicationRecord
  belongs_to :user
  belongs_to :vault

  validates :role, presence: true
  validates :user_id, uniqueness: { scope: :vault_id }
end
