class CreateMarkers < ActiveRecord::Migration[8.0]
  def change
    create_table :markers do |t|
      t.string :title
      t.float :lat
      t.float :lon

      t.timestamps
    end
  end
end
