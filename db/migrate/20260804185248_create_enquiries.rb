class CreateEnquiries < ActiveRecord::Migration[7.2]
  def change
    create_table :enquiries do |t|
      t.string :name
      t.string :email
      t.string :subject
      t.text :message
      t.string :ip_address

      t.timestamps
    end
  end
end
