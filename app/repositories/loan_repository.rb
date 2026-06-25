class LoanRepository
  def initialize(adapter: nil)
    @adapter = adapter || default_adapter
  end

  def all
    @adapter.all
  end

  def by_user(user_id)
    @adapter.by_user(user_id)
  end

  def find_by_dedupe(attrs)
    @adapter.find_by_dedupe(attrs)
  end

  def find_by_dedupe!(attrs)
    @adapter.find_by_dedupe!(attrs)
  end

  def find_by_user_and_police(user_id:, police_number:)
    @adapter.find_by_user_and_police(user_id: user_id, police_number: police_number)
  end

  def build(attrs)
    @adapter.build(attrs)
  end

  def save(loan)
    @adapter.save(loan)
  end

  def approve!(loan)
    @adapter.approve!(loan)
  end

  def reject!(loan)
    @adapter.reject!(loan)
  end

  def with_lock(loan, &)
    @adapter.with_lock(loan, &)
  end

  private

  def default_adapter
    case ENV.fetch("LOAN_REPOSITORY_BACKEND", "active_record")
    when "mongo"
      MongoLoanRepository.new
    else
      ActiveRecordLoanRepository.new
    end
  end
end
