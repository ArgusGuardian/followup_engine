class CreateBrands < ActiveRecord::Migration[7.1]
  def change
    create_table :brands, id: :uuid do |t|
      t.string :name, null: false
      t.string :timezone, null: false, default: 'UTC'

      t.timestamps
    end

    add_index :brands, :name
  end
end
