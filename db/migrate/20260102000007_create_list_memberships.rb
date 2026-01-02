class CreateListMemberships < ActiveRecord::Migration[7.1]
  def change
    create_table :list_memberships, id: :uuid do |t|
      t.references :contact_list, null: false, foreign_key: true, type: :uuid, index: false
      t.references :contact, null: false, foreign_key: true, type: :uuid, index: false

      t.timestamps
    end

    add_index :list_memberships, [:contact_list_id, :contact_id], unique: true, name: 'index_list_memberships_on_list_and_contact'
    add_index :list_memberships, :contact_id
  end
end
