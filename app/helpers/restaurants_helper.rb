module RestaurantsHelper
  def status_badge_class(restaurant)
    case restaurant.status
    when "active"
      "status-ok"
    when "paused"
      "status-warn"
    else
      "status-off"
    end
  end
end
