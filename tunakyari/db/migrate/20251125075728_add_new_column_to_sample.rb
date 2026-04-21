class AddNewColumnToSample < ActiveRecord::Migration[8.0]
  def change
    add_column :events, :place, :string
  end
end
