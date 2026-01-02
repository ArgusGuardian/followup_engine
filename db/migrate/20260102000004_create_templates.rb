class CreateTemplates < ActiveRecord::Migration[7.1]
  def change
    create_table :templates, id: :uuid do |t|
      t.references :brand, null: false, foreign_key: true, type: :uuid
      t.string :name, null: false
      t.text :content, null: false
      t.string :media_url
      t.string :message_type, null: false

      t.timestamps
    end

    add_index :templates, [:brand_id, :name]
    add_index :templates, :message_type
  end
end
