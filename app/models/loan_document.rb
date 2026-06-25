class LoanDocument
  include Mongoid::Document
  include Mongoid::Timestamps

  store_in collection: "loans"

  field :user_id, type: String
  field :mrp, type: Integer
  field :dp, type: Integer
  field :vehicle_year, type: Integer
  field :police_number, type: String
  field :machine_number, type: String
  field :status, type: String, default: "submitted"
  field :lock_version, type: Integer, default: 0

  index({ user_id: 1, police_number: 1, machine_number: 1 }, { unique: true, name: "idx_dedupe_user_police_machine" })

  validates :user_id, presence: true
  validates :mrp, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :dp, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :vehicle_year, presence: true, numericality: { only_integer: true, greater_than_or_equal_to: 1970, less_than_or_equal_to: Date.current.year }
  validates :police_number, presence: true
  validates :machine_number, presence: true

  validate :dp_less_than_mrp

  def submitted?
    status == "submitted"
  end

  def approved!
    update!(status: "approved")
  end

  def rejected!
    update!(status: "rejected")
  end

  private

  def dp_less_than_mrp
    return if dp.blank? || mrp.blank?
    return if dp <= mrp

    errors.add(:dp, "must be less than mrp #{mrp}")
  end
end
