class OrdersController < ApplicationController
  before_action :authenticate_customer!, only: [:index]

  def index
    @orders = current_customer.orders.includes(order_items: :product).order(created_at: :desc)
  end

  def new
    if session[:cart].blank?
      redirect_to cart_path, alert: "Your shopping cart is empty."
      return
    end

    @customer = customer_signed_in? ? current_customer : Customer.new
    @provinces = Province.order(:name)
    @cart_items, @subtotal = build_cart_summary
  end

  def create
    @provinces = Province.order(:name)
    @cart_items, @subtotal = build_cart_summary

    if @cart_items.empty?
      redirect_to cart_path, alert: "Your shopping cart is empty."
      return
    end

    if customer_signed_in?
      @customer = current_customer
      @customer.assign_attributes(customer_params)
    else
      @customer = Customer.new(customer_params)
      @customer.password = SecureRandom.hex(12) if @customer.encrypted_password.blank?
    end

    if @customer.save
      province = @customer.province
      gst = (@subtotal * province.gst).round(2)
      pst = (@subtotal * province.pst).round(2)
      hst = (@subtotal * province.hst).round(2)
      total = (@subtotal + gst + pst + hst).round(2)

      @order = @customer.orders.create!(
        status: "pending",
        subtotal: @subtotal,
        gst_amount: gst,
        pst_amount: pst,
        hst_amount: hst,
        total_amount: total
      )

      @cart_items.each do |item|
        @order.order_items.create!(
          product: item[:product],
          quantity: item[:quantity],
          price: item[:product].price
        )
      end

      if Stripe.api_key.present?
        checkout_session = create_stripe_checkout_session(@order, @cart_items)
        redirect_to checkout_session.url, allow_other_host: true
      else
        redirect_to payment_cancel_order_path(@order, sandbox: "1")
      end
    else
      render :new, status: :unprocessable_entity
    end
  end

  def payment_success
    @order = Order.find(params[:id])

    if params[:session_id].present? && Stripe.api_key.present?
      stripe_session = Stripe::Checkout::Session.retrieve(params[:session_id])
      payment_ref = stripe_session.payment_intent || stripe_session.id
      @order.update!(status: "paid", stripe_payment_id: payment_ref)
    elsif params[:test_card_confirmed].present?
      digits = params[:card_number].to_s.gsub(/\s+/, "")
      expiry = params[:card_expiry].to_s.strip
      cvc = params[:card_cvc].to_s.strip

      if digits == "4000000000000002"
        redirect_to payment_cancel_order_path(@order, sandbox: "1"), alert: "Your card was declined. Please try Stripe test card 4242 4242 4242 4242."
        return
      elsif digits != "4242424242424242" || !expiry.match?(/\A(0[1-9]|1[0-2])\/\d{2}\z/) || !cvc.match?(/\A\d{3,4}\z/)
        redirect_to payment_cancel_order_path(@order, sandbox: "1"), alert: "Invalid test card details. Use 4242 4242 4242 4242, a valid MM/YY expiry, and a 3-digit CVC."
        return
      end

      @order.update!(status: "paid", stripe_payment_id: "pi_test_#{SecureRandom.hex(10)}")
    end

    session[:cart] = {}
    redirect_to order_path(@order), notice: "Stripe payment confirmed (#{@order.stripe_payment_id})! Order status is now PAID."
  end

  def payment_cancel
    @order = Order.find(params[:id])
    @sandbox_mode = params[:sandbox].present?
  end

  def show
    @order = Order.includes(customer: :province, order_items: :product).find(params[:id])
  end

  private

  def create_stripe_checkout_session(order, cart_items)
    line_items = cart_items.map do |item|
      {
        price_data: {
          currency: "cad",
          product_data: { name: item[:product].title },
          unit_amount: (item[:product].price * 100).to_i
        },
        quantity: item[:quantity]
      }
    end

    total_tax = (order.gst_amount + order.pst_amount + order.hst_amount).round(2)
    if total_tax > 0
      line_items << {
        price_data: {
          currency: "cad",
          product_data: { name: "Provincial Sales Tax (#{order.customer.province.code})" },
          unit_amount: (total_tax * 100).to_i
        },
        quantity: 1
      }
    end

    Stripe::Checkout::Session.create(
      payment_method_types: ["card"],
      customer_email: order.customer.email,
      line_items: line_items,
      mode: "payment",
      success_url: "#{payment_success_order_url(order)}?session_id={CHECKOUT_SESSION_ID}",
      cancel_url: payment_cancel_order_url(order)
    )
  end

  def customer_params
    params.require(:customer).permit(:first_name, :last_name, :email, :phone, :street_address, :city, :postal_code, :province_id)
  end

  def build_cart_summary
    items = []
    subtotal = 0
    (session[:cart] || {}).each do |product_id, qty|
      product = Product.find_by(id: product_id)
      next unless product

      line_total = product.price * qty.to_i
      subtotal += line_total
      items << { product: product, quantity: qty.to_i, line_total: line_total }
    end
    [items, subtotal]
  end
end
