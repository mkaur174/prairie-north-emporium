class Order < ApplicationRecord
  STATUSES = %w[pending paid shipped cancelled].freeze

  belongs_to :customer
  has_many :order_items, dependent: :destroy
  has_many :products, through: :order_items

  validates :status, presence: true, inclusion: { in: STATUSES }
  validates :subtotal, :gst_amount, :pst_amount, :hst_amount, :total_amount,
            presence: true, numericality: { greater_than_or_equal_to: 0 }

  def status_badge_class
    case status
    when "paid" then "bg-success"
    when "shipped" then "bg-primary"
    when "cancelled" then "bg-danger"
    else "bg-warning text-dark"
    end
  end
end
