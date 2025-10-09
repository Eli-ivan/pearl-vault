class Document < ApplicationRecord
  belongs_to :vault
  belongs_to :user
end
