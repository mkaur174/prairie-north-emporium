class ReviewsController < ApplicationController
  before_action :authenticate_customer!

  def create
    @product = Product.find(params[:product_id])
    @review = @product.reviews.build(review_params)
    @review.customer = current_customer

    if @review.save
      redirect_to product_path(@product), notice: "Thank you! Your review has been posted."
    else
      redirect_to product_path(@product), alert: @review.errors.full_messages.to_sentence
    end
  end

  def destroy
    @product = Product.find(params[:product_id])
    @review = @product.reviews.find(params[:id])
    if @review.customer == current_customer
      @review.destroy
      redirect_to product_path(@product), notice: "Your review was deleted."
    else
      redirect_to product_path(@product), alert: "You can only delete your own reviews."
    end
  end

  private

  def review_params
    params.require(:review).permit(:rating, :comment)
  end
end
