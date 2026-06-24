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

  def self.profile(user_id)
    where(user_id: user_id).order(created_at: :desc)
  end
end



ServiceLoan


profile = Loan.profile(123)


{
    "user_id": "daniel",
    "dp": 1000000,
    "mrp": 30000000,
    "vehicle_year": 2018,
    "police_number": "B 12345 C",
    "machine_number": "123456",
    "police":[
      {"insure_name"}
    ]

}