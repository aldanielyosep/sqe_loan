module Loans
  class RejectService
    Result = Struct.new(:ok?, :loan, :error, keyword_init: true)

    def initialize(repository: LoanRepository.new)
      @repository = repository
    end

    def call(user_id:, police_number:)
      loan = @repository.find_by_user_and_police(user_id: user_id, police_number: police_number)
      return Result.new(ok?: false, error: :not_found) if loan.nil?

      status = :ok
      @repository.with_lock(loan) do
        status = :non_submitted unless loan.submitted?
        @repository.reject!(loan) if status == :ok
      end

      return Result.new(ok?: false, error: :non_submitted, loan: loan) if status == :non_submitted

      Result.new(ok?: true, loan: loan)
    end
  end
end
