module ApplicationHelper
  def render_flash
    return nil if flash.empty?
    safe_join(
      flash.map do |type, message|
        next if message.blank?
        content_tag(:div, message, class: "flash #{type}")
      end.compact
    )
  end
end
