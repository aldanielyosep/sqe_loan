class AddLockVersionToLoans < ActiveRecord::Migration[8.1]
  def change
    add_column :loans, :lock_version, :integer, default: 0, null: false
  end
end
