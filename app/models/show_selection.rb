class ShowSelection < ApplicationRecord
  belongs_to :show
  belongs_to :user

  validates :user, uniqueness: { scope: :show }
end
