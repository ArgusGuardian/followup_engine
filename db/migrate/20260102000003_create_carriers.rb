class CreateCarriers < ActiveRecord::Migration[7.1]
  def change
    create_table :carriers, id: :uuid do |t|
      t.references :brand, null: false, foreign_key: true, type: :uuid
      t.string :name, null: false
      t.string :channel, null: false
      t.jsonb :configuration, null: false, default: {}

      t.timestamps
    end

    add_index :carriers, :channel
    add_index :carriers, [:brand_id, :name], unique: true
  end
end
