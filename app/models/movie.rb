class Movie < ApplicationRecord
  has_many :ratings, dependent: :destroy

  validates :title, presence: true
  validates :imdb_id, presence: true, uniqueness: true
end