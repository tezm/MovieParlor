class Rating < ApplicationRecord
  belongs_to :movie

  validates :source, presence: true, uniqueness: { scope: :movie_id }
  validates :value, presence: true
end