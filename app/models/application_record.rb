class ApplicationRecord < ActiveRecord::Base
  primary_abstract_class

  CENTS_PER_DOLLAR = 100
  VALID_EMAIL_REGEX = /\A[a-zA-Z0-9._-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,4}\z/
end
