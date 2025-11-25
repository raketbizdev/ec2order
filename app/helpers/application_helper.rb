module ApplicationHelper
  def dashboard_role_label(user = current_user, restaurant = current_restaurant)
    return "Admin dashboard" if user&.has_role?(:admin)

    if restaurant
      return "Owner dashboard" if user&.has_role?(:owner, restaurant)
      return "Staff dashboard" if user&.has_role?(:staff, restaurant)
    end

    "Dashboard"
  end

  def form_title(record)
    action_label =
      if record.new_record?
        "New"
      else
        "Edit"
      end

    model_label = record.model_name.human

    "#{action_label} #{model_label}"
  end
  
end
