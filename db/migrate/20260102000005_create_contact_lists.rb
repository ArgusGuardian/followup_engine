class CreateContactLists < ActiveRecord::Migration[7.1]
  def change
    create_table :contact_lists, id: :uuid do |t|
      t.references :brand, null: false, foreign_key: true, type: :uuid
      t.string :name, null: false

      t.timestamps
    end

    add_index :contact_lists, [:brand_id, :name], unique: true
  end
end
