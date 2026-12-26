# Manages the menu shown under the LINE chat. Used by the line:* rake tasks.
# Every method raises LineMessaging::ApiError if LINE refuses the request.
class LineRichMenu
  IMAGE_PATH = Rails.root.join("public", "line_richmenu.png")

  class << self
    # Creates the menu, uploads its image and makes it the default. Returns the menu's ID.
    def setup(image_path: IMAGE_PATH)
      # LINE refuses to set a menu without an image as the default, so check before creating one.
      raise ArgumentError, "Rich Menu image not found. Create a 2500x1686 image at: #{image_path}" unless File.exist?(image_path)

      id = check!(api.create_rich_menu_with_http_info(rich_menu_request: definition)).rich_menu_id
      File.open(image_path, "rb") do |file|
        check!(LineMessaging.blob_api.set_rich_menu_image_with_http_info(rich_menu_id: id, body: file))
      end
      check!(api.set_default_rich_menu_with_http_info(rich_menu_id: id))
      id
    end

    def list
      check!(api.get_rich_menu_list_with_http_info).richmenus
    end

    # The default menu's ID, or nil if none is set.
    def default_id
      response = api.get_default_rich_menu_id_with_http_info
      return nil if response[1] == 404

      check!(response).rich_menu_id
    end

    def delete(id)
      check!(api.delete_rich_menu_with_http_info(rich_menu_id: id))
    end

    private

    delegate :api, :check!, to: LineMessaging

    def definition
      {
        size: { width: 2500, height: 1686 },
        selected: true,
        name: "Fortune Telling Menu",
        chatBarText: "เมนูดูดวง 🔮",
        areas: [
          # แถวบน
          area(0, 0, 833, message("ดูดวงวันนี้")),
          area(833, 0, 834, message("ดูดวงสัปดาห์")),
          area(1667, 0, 833, message("ดูดวงเดือน")),
          # แถวล่าง
          area(0, 843, 833, message("ประวัติ")),
          area(833, 843, 834, message("โปรไฟล์")),
          area(1667, 843, 833, { type: "uri", uri: ENV["APP_URL"] || "http://localhost:3000" })
        ]
      }
    end

    def area(x, y, width, action)
      { bounds: { x: x, y: y, width: width, height: 843 }, action: action }
    end

    def message(text)
      { type: "message", text: text }
    end
  end
end
