class CartsController < ApplicationController
  before_action :initialize_cart

  def show
    @cart_items = []
    @subtotal = 0

    session[:cart].each do |product_id, qty|
      product = Product.find_by(id: product_id)
      next unless product

      line_total = product.price * qty.to_i
      @subtotal += line_total
      @cart_items << { product: product, quantity: qty.to_i, line_total: line_total }
    end
  end

  def add
    id = params[:product_id].to_s
    session[:cart][id] = (session[:cart][id] || 0) + 1
    redirect_back fallback_location: root_path, notice: "Added item to your shopping cart."
  end

  def update
    id = params[:product_id].to_s
    qty = params[:quantity].to_i
    if qty > 0
      session[:cart][id] = qty
    else
      session[:cart].delete(id)
    end
    redirect_to cart_path, notice: "Cart updated."
  end

  def remove
    id = params[:product_id].to_s
    session[:cart].delete(id)
    redirect_to cart_path, notice: "Item removed from cart."
  end

  private

  def initialize_cart
    session[:cart] ||= {}
  end
end
