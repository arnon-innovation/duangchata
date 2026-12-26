require "test_helper"

class LineRichMenuTest < ActiveSupport::TestCase
  test "setup creates the menu, uploads the image and makes it the default" do
    @line.respond("POST /v2/bot/richmenu", 200, { richMenuId: "richmenu-1" })
    image = file_fixture("rich_menu.png")

    assert_equal "richmenu-1", LineRichMenu.setup(image_path: image)

    create, upload, default = @line.requests
    assert_equal 6, create.body["areas"].size
    assert_equal "เมนูดูดวง 🔮", create.body["chatBarText"]
    assert_equal [ "/v2/bot/richmenu/richmenu-1/content", "image/png", image.binread ], [ upload.path, upload.content_type, upload.body ]
    assert_equal "/v2/bot/user/all/richmenu/richmenu-1", default.path
  end

  test "setup stops before calling LINE when the image is missing" do
    assert_raises(ArgumentError) { LineRichMenu.setup(image_path: "/nonexistent.png") }
    assert_empty @line.requests
  end

  test "setup reports a refused menu" do
    @line.respond("POST /v2/bot/richmenu", 400, { message: "bad menu" })
    error = assert_raises(LineMessaging::ApiError) { LineRichMenu.setup(image_path: file_fixture("rich_menu.png")) }
    assert_match "400", error.message
  end

  test "lists and deletes menus" do
    menu = { richMenuId: "richmenu-1", name: "Menu", chatBarText: "เมนู", selected: true, size: { width: 2500, height: 1686 }, areas: [] }
    @line.respond("GET /v2/bot/richmenu/list", 200, { richmenus: [ menu ] })
    @line.respond("GET /v2/bot/user/all/richmenu", 404)

    listed = LineRichMenu.list.sole
    assert_equal [ "richmenu-1", "Menu", "เมนู", true ], [ listed.rich_menu_id, listed.name, listed.chat_bar_text, listed.selected ]
    assert_nil LineRichMenu.default_id

    LineRichMenu.delete("richmenu-1")
    assert_equal [ "DELETE", "/v2/bot/richmenu/richmenu-1" ], [ @line.requests.last.method, @line.requests.last.path ]
  end
end
