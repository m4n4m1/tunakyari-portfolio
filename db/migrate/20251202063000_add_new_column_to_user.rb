class AddNewColumnToUser < ActiveRecord::Migration[8.0]
  def change
    add_column :users, :password_digest, :string unless column_exists?(:users, :password_digest)
  end
end
