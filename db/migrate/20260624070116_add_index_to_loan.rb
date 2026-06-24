class AddIndexToLoan < ActiveRecord::Migration[8.1]
  def change
    add_index :loans, [ :user_id, :police_number, :machine_number ], unique: true, name: "index_loans_on_user_police_machine"
  end
end
