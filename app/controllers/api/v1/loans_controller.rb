class Api::V1::LoansController < ApplicationController
  def index
    loans = loan_repository.all
    render json: loans
  end

  def show
    loans = loan_repository.by_user(params[:id])
    if loans.empty?
      render json: { error: "No loans found for user_id #{params[:id]}" }, status: :not_found
    else
      render json: {
        user_id: params[:id],
        loans: loans.map { |l| loan_json_format(l) }
      }, status: :ok
    end
  end

  def create
    existing_loan = loan_repository.find_by_dedupe(dedupe_params)
    if existing_loan.present?
      return render json: {
        user_id: existing_loan.user_id,
        loans: [ loan_json_format(existing_loan) ]
      }, status: :ok
    end
    loan = loan_repository.build(loan_params)

    begin
      if loan_repository.save(loan)
        loans = loan_repository.by_user(loan.user_id)

        render json: {
          user_id: loan.user_id,
          loans: loans.map { |l| loan_json_format(l) }
        }, status: :created
      else
        render json: loan.errors, status: :unprocessable_entity
      end
    rescue ActiveRecord::RecordNotUnique
      existing_loan = loan_repository.find_by_dedupe!(dedupe_params)
      render json: {
        user_id: existing_loan.user_id,
        loans: [ loan_json_format(existing_loan) ]
      }, status: :ok
    end
  end

  def approve
    result = approve_service.call(user_id: params[:user_id], police_number: params[:police_number])

    if result.ok?
      render json: {
        user_id: result.loan.user_id,
        police_number: result.loan.police_number,
        message: "Loan updated successfully."
      }
    elsif result.error == :conflict
      render json: {
        error: "loan_conflict",
        error_description: "Loan was modified by another request"
      }, status: :conflict
    elsif result.error == :non_submitted
      render json: { error: "loan_not_found", error_description: "No submitted loan found" }, status: :not_found
    else
      render json: { error: "loan_not_found", error_description: "Loan not Found" }, status: :not_found
    end
  end

  def reject
    result = reject_service.call(user_id: params[:user_id], police_number: params[:police_number])

    if result.ok?
      render json: {
        user_id: result.loan.user_id,
        police_number: result.loan.police_number,
        message: "Loan updated successfully."
      }
    elsif result.error == :non_submitted
      render json: { error: "loan_not_found", error_description: "No submitted loan found" }, status: :not_found
    else
      render json: { error: "loan_not_found", error_description: "Loan not Found" }, status: :not_found
    end
  end

  private

  def loan_params
    params.require(:loan).permit(:user_id, :mrp, :dp, :vehicle_year, :police_number, :machine_number)
  end

  def loan_json_format(loan)
    {
      mrp: loan.mrp,
      dp: loan.dp,
      vehicle_year: loan.vehicle_year,
      police_number: loan.police_number,
      machine_number: loan.machine_number,
      status: loan.status
    }
  end

  def dedupe_params
    loan_params.slice(:user_id, :police_number, :machine_number)
  end

  def loan_repository
    @loan_repository ||= LoanRepository.new
  end

  def approve_service
    @approve_service ||= Loans::ApproveService.new(repository: loan_repository)
  end

  def reject_service
    @reject_service ||= Loans::RejectService.new(repository: loan_repository)
  end
end
