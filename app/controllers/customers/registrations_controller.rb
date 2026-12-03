class Customers::RegistrationsController < Devise::RegistrationsController
  def create
    existing = Customer.find_by(email: sign_up_params[:email]&.downcase&.strip)

    if existing && existing.encrypted_password.present?
      redirect_to new_customer_session_path, alert: "An account with that email already exists. Please sign in instead."
      return
    end

    if existing && existing.encrypted_password.blank?
      if existing.update(sign_up_params)
        sign_up(resource_name, existing)
        redirect_to after_sign_up_path_for(existing), notice: "Account created and linked to your previous orders!"
      else
        self.resource = existing
        clean_up_passwords(resource)
        render :new, status: :unprocessable_entity
      end
    else
      super
    end
  end
end
