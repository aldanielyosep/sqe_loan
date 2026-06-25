class ActiveRecordLoanRepository
  def all
    Loan.all
  end

  def by_user(user_id)
    Loan.where(user_id: user_id).order(created_at: :desc)
  end

  def find_by_dedupe(attrs)
    Loan.find_by(attrs)
  end

  def find_by_dedupe!(attrs)
    Loan.find_by!(attrs)
  end

  def find_by_user_and_police(user_id:, police_number:)
    Loan.find_by(user_id: user_id, police_number: police_number)
  end

  def build(attrs)
    Loan.new(attrs)
  end

  def save(loan)
    loan.save
  end

  def approve!(loan)
    loan.approved!
  end

  def reject!(loan)
    loan.rejected!
  end

  def with_lock(loan, &)
    loan.with_lock(&)
  end
end
