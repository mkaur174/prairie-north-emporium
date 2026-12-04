class Review < ApplicationRecord
  belongs_to :product
  belongs_to :customer

  validates :rating, presence: true, inclusion: { in: 1..5, message: "must be between 1 and 5 stars" }
  validates :comment, presence: true, length: { minimum: 5, maximum: 1000 }
  validates :customer_id, uniqueness: { scope: :product_id, message: "has already reviewed this product" }
end
