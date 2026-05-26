class AddNewColumnToUser < ActiveRecord::Migration[7.0]
  def change
    # addcolumn :テーブル名, :カラム名, :データ型
    add_column :Users, :password_digest, :string
  end
end
