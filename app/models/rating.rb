class Rating < ApplicationRecord
  belongs_to :movie

  validates :source, presence: true, uniqueness: { scope: :movie_id }
  validates :value, presence: true

  # For user-submitted ratings: value must be a number 1..10
  validate :user_rating_within_range
  before_validation :normalize_user_rating

  private

  def user_rating_within_range
    return unless source == 'user'
    return if value.blank?
    num = begin
      Float(value)
    rescue StandardError
      nil
    end
    if num.nil?
      errors.add(:value, 'must be a number between 1 and 10')
      return
    end
    unless num >= 1 && num <= 10
      errors.add(:value, 'must be between 1 and 10')
    end
  end

  def normalize_user_rating
    return unless source == 'user'
    return if value.blank?
    num = begin
      Float(value)
    rescue StandardError
      nil
    end
    self.normalized_value = num if num
  end
end