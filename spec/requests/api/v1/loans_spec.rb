require 'swagger_helper'

RSpec.describe "Api::V1::Loans", type: :request do
  describe "GET /index" do
    path "/api/v1/loans" do
      get "List loans" do
        tags "Loans"
        produces "application/json"

        response "200", "loans listed" do
          let!(:loan_one) { create(:loan, dp: 100, mrp: 500) }
          let!(:loan_two) { create(:loan, dp: 200, mrp: 600) }

          run_test! do |response|
            expect(response).to have_http_status(:success)
            body = JSON.parse(response.body)
            expect(body.size).to eq(2)
            expect(body[0]["dp"]).to eq(100)
            expect(body[0]["mrp"]).to eq(500)
            expect(body[1]["dp"]).to eq(200)
            expect(body[1]["mrp"]).to eq(600)
          end
        end
      end
    end
  end

  describe "GET /show" do
    path "/api/v1/loans/{user_id}" do
      get "Show loan" do
        tags "Loans"
        produces "application/json"
        parameter name: :user_id, in: :path, schema: { type: :string }, required: true

        response "200", "loan shown" do
            let(:user_id) { "abc123" }
          before do
            create(:loan, user_id: "abc123", dp: 100, mrp: 500)
            create(:loan, user_id: "abc124", dp: 200, mrp: 600)
          end

          run_test! do |response|
            body = JSON.parse(response.body)
            expect(body["user_id"]).to eq("abc123")
            expect(body["loans"].size).to eq(1)
          end
        end

        response "404", "loan not found" do
            let(:user_id) { "abc125" }
          before do
            create(:loan, user_id: "abc123", dp: 100, mrp: 500)
            create(:loan, user_id: "abc124", dp: 200, mrp: 600)
          end

          run_test! do |response|
            body = JSON.parse(response.body)
            expect(body["error"]).to eq("No loans found for user_id abc125")
          end
        end
      end
    end
  end

  describe "POST /create" do
    path "/api/v1/loans" do
      post "Create loan" do
        tags "Loans"
        consumes "application/json"
        produces "application/json"

        parameter name: :loan, in: :body, schema: {
          type: :object,
          properties: {
            loan: {
              type: :object,
              properties: {
                user_id: { type: :string },
                dp: { type: :integer },
                mrp: { type: :integer },
                vehicle_year: { type: :integer },
                police_number: { type: :string },
                machine_number: { type: :string }
              },
              required: %w[user_id dp mrp vehicle_year police_number machine_number]
            }
          },
          required: [ "loan" ]
        }

        response "201", "loan created" do
          let(:loan) do
            {
              loan: {
                user_id: "abc123",
                dp: 100,
                mrp: 500,
                vehicle_year: 2020,
                police_number: "AA1234BB",
                machine_number: "ENG5678"
              }
            }
          end

          run_test! do |response|
            expect(response).to have_http_status(:created)
            body = JSON.parse(response.body)
            expect(body["loans"].size).to eq(1)
            expect(body["loans"][0]["dp"]).to eq(100)
            expect(body["loans"][0]["mrp"]).to eq(500)
            expect(body["loans"][0]["status"]).to eq("submitted")
          end
        end

        response "200", "loan already exists" do
          let(:loan) do
            {
              loan: {
                user_id: "abc123",
                dp: 100,
                mrp: 500,
                vehicle_year: 2020,
                police_number: "AA1234BB",
                machine_number: "ENG5678"
              }
            }
          end

          before do
            create(
              :loan,
              user_id: loan[:loan][:user_id],
              dp: loan[:loan][:dp],
              mrp: loan[:loan][:mrp],
              vehicle_year: loan[:loan][:vehicle_year],
              police_number: loan[:loan][:police_number],
              machine_number: loan[:loan][:machine_number],
              status: :submitted
            )
          end

          run_test! do |response|
            expect(response).to have_http_status(:ok)
            body = JSON.parse(response.body)
            expect(body["loans"].size).to eq(1)
            expect(body["loans"][0]["dp"]).to eq(100)
            expect(body["loans"][0]["mrp"]).to eq(500)
            expect(body["loans"][0]["police_number"]).to eq("AA1234BB")
            expect(body["loans"][0]["status"]).to eq("submitted")
          end
        end

        response "422", "invalid params" do
          let(:loan) { { loan: { user_id: "", dp: -1, mrp: nil } } }

          run_test! do |response|
            expect(response).to have_http_status(:unprocessable_entity)
          end
        end

        response "200", "loan already exists due to race condition" do
          let(:loan) do
            {
              loan: {
                user_id: "abc123",
                dp: 100,
                mrp: 500,
                vehicle_year: 2020,
                police_number: "AA1234BB",
                machine_number: "ENG5678"
              }
            }
          end

          before do
            create(
              :loan,
              user_id: "abc123",
              dp: 100,
              mrp: 500,
              vehicle_year: 2020,
              police_number: "AA1234BB",
              machine_number: "ENG5678"
            )

            allow_any_instance_of(Loan)
              .to receive(:save)
              .and_raise(ActiveRecord::RecordNotUnique)
          end

          run_test! do |response|
            expect(response).to have_http_status(:ok)
            body = JSON.parse(response.body)
            expect(body["user_id"]).to eq("abc123")
            expect(body["loans"].size).to eq(1)
          end
        end
      end
    end
  end

  describe "GET /approve" do
    path "/api/v1/loans/approve" do
      patch "Approve loan" do
        tags "Loans"
        consumes "application/json"
        produces "application/json"

        parameter name: :approve_payload, in: :body, schema: {
          type: :object,
          properties: {
            user_id: { type: :string },
            police_number: { type: :string }
          },
          required: %w[user_id police_number]
        }

        response "200", "loan approved" do
          let(:approve_payload) do
            {
              user_id: "abc123",
              police_number: "AA1234BB"
            }
          end

          before do
            create(:loan, user_id: "abc123", dp: 100, mrp: 500, vehicle_year: 2020, police_number: "AA1234BB", machine_number: "ENG5678", status: :submitted)
          end

          run_test! do |response|
            body = JSON.parse(response.body)
            expect(body["user_id"]).to eq("abc123")
            expect(body["police_number"]).to eq("AA1234BB")
            expect(body["message"]).to eq("Loan updated successfully.")
          end
        end

        response "404", "loan not found" do
          let(:approve_payload) do
            {
              user_id: "abc1234",
              police_number: "AA1234BB"
            }
          end

          before do
            create(:loan, user_id: "abc123", dp: 100, mrp: 500, vehicle_year: 2020, police_number: "AA1234BB", machine_number: "ENG5678", status: :submitted)
          end

          run_test! do |response|
            body = JSON.parse(response.body)
            expect(body["error"]).to eq("loan_not_found")
            expect(body["error_description"]).to eq("Loan not Found")
          end
        end

        response "404", "loan submitted not found" do
          let(:approve_payload) do
            {
              user_id: "abc123",
              police_number: "AA1234BB"
            }
          end

          before do
            create(:loan, user_id: "abc123", dp: 100, mrp: 500, vehicle_year: 2020, police_number: "AA1234BB", machine_number: "ENG5678", status: :approved)
          end

          run_test! do |response|
            body = JSON.parse(response.body)
            expect(body["error"]).to eq("loan_not_found")
            expect(body["error_description"]).to eq("No submitted loan found")
          end
        end

        response "409", "loan conflict" do
          let(:approve_payload) do
            {
              user_id: "abc123",
              police_number: "AA1234BB"
            }
          end

          before do
            create(:loan, user_id: "abc123", dp: 100, mrp: 500, vehicle_year: 2020, police_number: "AA1234BB", machine_number: "ENG5678", status: :submitted)
            allow_any_instance_of(Loan)
              .to receive(:approved!)
              .and_raise(ActiveRecord::StaleObjectError.new(Loan.new, "update"))
          end

          run_test! do |response|
            body = JSON.parse(response.body)
            expect(body["error"]).to eq("loan_conflict")
            expect(body["error_description"]).to eq("Loan was modified by another request")
          end
        end
      end
    end
  end

  describe "GET /reject" do
    path "/api/v1/loans/reject" do
      patch "Reject loan" do
        tags "Loans"
        consumes "application/json"
        produces "application/json"

        parameter name: :reject_payload, in: :body, schema: {
          type: :object,
          properties: {
            user_id: { type: :string },
            police_number: { type: :string }
          },
          required: %w[user_id police_number]
        }

        response "200", "loan rejected" do
          let(:reject_payload) do
            {
              user_id: "abc123",
              police_number: "AA1234BB"
            }
          end

          let(:lock_called) { { value: false } }

          before do
            create(:loan, user_id: "abc123", dp: 100, mrp: 500, vehicle_year: 2020, police_number: "AA1234BB", machine_number: "ENG5678", status: :submitted)

            allow_any_instance_of(Loan)
              .to receive(:with_lock)
              .and_wrap_original do |method, *args, &block|
                lock_called[:value] = true
                method.call(*args, &block)
              end
          end

          run_test! do |response|
            body = JSON.parse(response.body)
            expect(body["user_id"]).to eq("abc123")
            expect(body["police_number"]).to eq("AA1234BB")
            expect(body["message"]).to eq("Loan updated successfully.")
            expect(lock_called[:value]).to eq(true)
          end
        end

        response "404", "loan not found" do
          let(:reject_payload) do
            {
              user_id: "abc1234",
              police_number: "AA1234BB"
            }
          end

          before do
            create(:loan, user_id: "abc123", dp: 100, mrp: 500, vehicle_year: 2020, police_number: "AA1234BB", machine_number: "ENG5678", status: :submitted)
          end

          run_test! do |response|
            body = JSON.parse(response.body)
            expect(body["error"]).to eq("loan_not_found")
            expect(body["error_description"]).to eq("Loan not Found")
          end
        end

        response "404", "loan submitted not found" do
          let(:reject_payload) do
            {
              user_id: "abc123",
              police_number: "AA1234BB"
            }
          end

          before do
            create(:loan, user_id: "abc123", dp: 100, mrp: 500, vehicle_year: 2020, police_number: "AA1234BB", machine_number: "ENG5678", status: :approved)
          end

          run_test! do |response|
            body = JSON.parse(response.body)
            expect(body["error"]).to eq("loan_not_found")
            expect(body["error_description"]).to eq("No submitted loan found")
          end
        end
      end
    end
  end
end
