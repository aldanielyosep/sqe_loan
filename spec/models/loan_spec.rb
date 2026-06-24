require 'swagger_helper'

RSpec.describe Loan, type: :model do
  describe 'validations' do
    it { is_expected.to validate_presence_of(:user_id) }
    it { is_expected.to validate_presence_of(:mrp) }
    it { is_expected.to validate_presence_of(:dp) }
    it { is_expected.to validate_presence_of(:vehicle_year) }
    it { is_expected.to validate_presence_of(:police_number) }
    it { is_expected.to validate_presence_of(:machine_number) }

    it { is_expected.to validate_numericality_of(:mrp).is_greater_than_or_equal_to(0) }
    it { is_expected.to validate_numericality_of(:dp).is_greater_than_or_equal_to(0) }

    it do
      is_expected.to validate_numericality_of(:vehicle_year)
        .only_integer
        .is_greater_than_or_equal_to(1970)
        .is_less_than_or_equal_to(Date.current.year)
    end

    it 'validates that dp is less than or equal to mrp' do
      loan = build(:loan, dp: 600, mrp: 500)
      expect(loan).not_to be_valid
      expect(loan.errors[:dp]).to include("must be less than mrp 500")
    end

    it "has a unique composite index on user_id, police_number, and machine_number" do
      indexes = ActiveRecord::Base.connection.indexes(:loans)
      index = indexes.find { |i| i.columns == %w[user_id police_number machine_number] }

      expect(index).not_to be_nil
      expect(index.unique).to eq(true)
    end
  end
end
