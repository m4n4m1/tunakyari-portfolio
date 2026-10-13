class CreateReports < ActiveRecord::Migration[8.0]
  def change
    create_table :reports do |t|
      t.string :title
      t.string :body
      t.string :company_name
      t.integer :user_id

      t.timestamps
    end
  end
end
