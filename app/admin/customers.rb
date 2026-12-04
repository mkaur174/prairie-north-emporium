ActiveAdmin.register Customer do
  actions :index, :show

  filter :first_name
  filter :last_name
  filter :email
  filter :city
  filter :province

  index do
    id_column
    column :first_name
    column :last_name
    column :email
    column :phone
    column :street_address
    column :city
    column :province
    column :postal_code
    column :created_at
    actions
  end
end
