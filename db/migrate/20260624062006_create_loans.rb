class CreateLoans < ActiveRecord::Migration[8.1]
  def change
    create_table :loans do |t|
      t.string :user_id, null: false
      t.bigint :mrp, null: false
      t.bigint :dp, null: false
      t.integer :vehicle_year, null: false
      t.string :police_number, null: false
      t.string :machine_number, null: false
      t.integer :status, default: 0, null: false

      t.timestamps
    end
  end
end
