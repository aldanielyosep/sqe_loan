module Loans
  class ApproveService
    Result = Struct.new(:ok?, :loan, :error, keyword_init: true)

    def initialize(repository: LoanRepository.new)
      @repository = repository
    end

    def call(user_id:, police_number:)
      loan = @repository.find_by_user_and_police(user_id: user_id, police_number: police_number)
      return Result.new(ok?: false, error: :not_found) if loan.nil?
      return Result.new(ok?: false, error: :non_submitted, loan: loan) unless loan.submitted?

      @repository.approve!(loan)
      Result.new(ok?: true, loan: loan)
    rescue ActiveRecord::StaleObjectError
      Result.new(ok?: false, error: :conflict, loan: loan)
    end
  end
end
