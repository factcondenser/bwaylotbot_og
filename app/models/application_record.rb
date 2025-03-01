class ApplicationRecord < ActiveRecord::Base
  primary_abstract_class

  CENTS_PER_DOLLAR = 100
  VALID_EMAIL_REGEX = /\A[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,64}\z/i
end
