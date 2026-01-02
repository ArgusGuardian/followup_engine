class CreateContacts < ActiveRecord::Migration[7.1]
  def change
    create_table :contacts, id: :uuid do |t|
      t.references :brand, null: false, foreign_key: true, type: :uuid
      t.string :phone_number, null: false
      t.string :first_name
      t.string :last_name
      t.string :email

      t.timestamps
    end

    add_index :contacts, [:brand_id, :phone_number], unique: true
    add_index :contacts, :phone_number
    add_index :contacts, :email
  end
end
