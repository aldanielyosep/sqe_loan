class Loan < ApplicationRecord
  enum :status, { submitted: 0, approved: 1, rejected: 2 }

  validates :user_id, presence: true
  validates :mrp, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :dp, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :vehicle_year, presence: true, numericality: { only_integer: true, greater_than_or_equal_to: 1970, less_than_or_equal_to: Date.current.year }
  validates :police_number, presence: true
  validates :machine_number, presence: true

  validate :dp_less_than_mrp

  def dp_less_than_mrp
    return if dp.blank? || mrp.blank?
    return if dp <= mrp

    errors.add(:dp, "must be less than mrp #{mrp}")
  end
end
