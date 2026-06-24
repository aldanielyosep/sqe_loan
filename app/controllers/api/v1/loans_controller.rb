class Api::V1::LoansController < ApplicationController
  def index
    loans = Loan.all
    render json: loans
  end

  def show
    loans = Loan.where(user_id: params[:id]).order(created_at: :desc)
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
    existing_loan = Loan.find_by(dedupe_params)
    if existing_loan.present?
      return render json: {
        user_id: existing_loan.user_id,
        loans: [ loan_json_format(existing_loan) ]
      }, status: :ok
    end
    loan = Loan.new(loan_params)

    begin
      if loan.save
        loans = Loan.where(user_id: loan.user_id).order(created_at: :desc)

        render json: {
          user_id: loan.user_id,
          loans: loans.map { |l| loan_json_format(l) }
        }, status: :created
      else
        render json: loan.errors, status: :unprocessable_entity
      end
    rescue ActiveRecord::RecordNotUnique
      existing_loan = Loan.find_by!(dedupe_params)
      render json: {
        user_id: existing_loan.user_id,
        loans: [ loan_json_format(existing_loan) ]
      }, status: :ok
    end
  end

  def approve
    loan = Loan.find_by(user_id: params[:user_id], police_number: params[:police_number])
    if loan.nil?
      render json: { error: "loan_not_found", error_description: "Loan not Found" }, status: :not_found
    elsif !loan.submitted?
      render json: { error: "loan_not_found", error_description: "No submitted loan found" }, status: :not_found
    else
      begin
        loan.approved!
      rescue ActiveRecord::StaleObjectError
        return render json: {
          error: "loan_conflict",
          error_description: "Loan was modified by another request"
        }, status: :conflict
      end

      render json: {
        user_id: loan.user_id,
        police_number: loan.police_number,
        message: "Loan updated successfully."
      }
    end
  end

  def reject
    loan = Loan.find_by(user_id: params[:user_id], police_number: params[:police_number])
    if loan.nil?
      render json: { error: "loan_not_found", error_description: "Loan not Found" }, status: :not_found
    else
      loan.with_lock do
        unless loan.submitted?
          return render json: { error: "loan_not_found", error_description: "No submitted loan found" }, status: :not_found
        end

        loan.rejected!
      end

      render json: {
        user_id: loan.user_id,
        police_number: loan.police_number,
        message: "Loan updated successfully."
      }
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
end
