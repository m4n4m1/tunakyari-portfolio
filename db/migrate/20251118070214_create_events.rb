class CreateEvents < ActiveRecord::Migration[8.0]
  def change
    create_table :events do |t|
      t.string :title
      t.string :body
      t.datetime :time
      t.boolean :online

      t.timestamps
    end
  end
end
