ActiveAdmin.register Review do
  actions :index, :show, :destroy

  filter :product
  filter :customer
  filter :rating
  filter :created_at

  index do
    id_column
    column :product
    column("Customer") { |r| "#{r.customer.full_name} (#{r.customer.email})" }
    column("Rating") { |r| "#{r.rating} / 5" }
    column :comment
    column :created_at
    actions
  end
end
