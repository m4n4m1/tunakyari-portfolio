class AddOwnershipToEvents < ActiveRecord::Migration[8.0]
  def change
    add_reference :events,
                  :user,
                  null: true,
                  foreign_key: true

    add_column :events,
               :event_type,
               :string,
               default: "user_event",
               null: false

    add_index :events, :event_type
  end
end
