class MongoLoanRepository
  @mutex_map = {}
  @mutex_guard = Mutex.new

  class << self
    attr_reader :mutex_guard, :mutex_map
  end

  def initialize
    require "mongoid"
    Mongoid.load!(Rails.root.join("config/mongoid.yml"), Rails.env) unless Mongoid::Config.clients.any?
  end

  def all
    LoanDocument.all
  end

  def by_user(user_id)
    LoanDocument.where(user_id: user_id).order_by(created_at: :desc)
  end

  def find_by_dedupe(attrs)
    LoanDocument.where(attrs).first
  end

  def find_by_dedupe!(attrs)
    find_by_dedupe(attrs) || raise(Mongoid::Errors::DocumentNotFound.new(LoanDocument, attrs))
  end

  def find_by_user_and_police(user_id:, police_number:)
    LoanDocument.where(user_id: user_id, police_number: police_number).first
  end

  def build(attrs)
    LoanDocument.new(attrs)
  end

  def save(loan)
    loan.save
  end

  def approve!(loan)
    updated = LoanDocument.where(
      _id: loan.id,
      status: "submitted",
      lock_version: loan.lock_version
    ).find_one_and_update(
      {
        "$set" => { status: "approved", updated_at: Time.current },
        "$inc" => { lock_version: 1 }
      },
      return_document: :after
    )

    raise ActiveRecord::StaleObjectError.new(loan, "update") if updated.nil?

    loan.status = updated.status
    loan.lock_version = updated.lock_version
    loan
  end

  def reject!(loan)
    loan.update!(status: "rejected")
  end

  def with_lock(loan)
    mutex_for(loan.id.to_s).synchronize { yield }
  end

  private

  def mutex_for(key)
    self.class.mutex_guard.synchronize do
      self.class.mutex_map[key] ||= Mutex.new
    end
  end
end
