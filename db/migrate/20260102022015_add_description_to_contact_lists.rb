class AddDescriptionToContactLists < ActiveRecord::Migration[7.1]
  def change
    add_column :contact_lists, :description, :text
  end
end
