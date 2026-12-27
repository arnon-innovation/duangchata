require "test_helper"

class PaymentsControllerTest < ActionDispatch::IntegrationTest
  setup { @member = members(:web) }

  test "every page requires signing in" do
    [ payments_path, new_payment_path, history_payments_path, payment_path(transactions(:pending)) ].each do |path|
      get path
      assert_redirected_to login_path
    end
  end

  test "lists active packages and recent transactions" do
    sign_in @member
    get payments_path

    assert_response :success
    assert_select "h3", text: packages(:popular).name
    assert_select "h3", text: packages(:retired).name, count: 0
    assert_includes response.body, "หมดอายุ"
  end

  test "choosing a package shows only that package" do
    sign_in @member
    get new_payment_path
    assert_select "form input[name=package_id]", count: 2

    get new_payment_path(package_id: packages(:popular).id)
    assert_select "form input[name=package_id]", count: 1
    assert_includes response.body, "โบนัส 20%"
  end

  test "buying a package charges the package's price, whatever the form says" do
    sign_in @member
    post payments_path, params: { package_id: packages(:popular).id, amount: 1, credits: 99_999 }

    transaction = @member.transactions.recent.first
    assert_redirected_to payment_path(transaction)
    assert_equal [ packages(:popular), 500, 600, "pending" ], [ transaction.package, transaction.amount, transaction.credits, transaction.status ]
    assert_equal transaction.reference_number, JSON.parse(transaction.promptpay_qr_data)["reference"]
  end

  test "a retired or unknown package cannot be bought" do
    sign_in @member
    assert_no_difference -> { Transaction.count } do
      [ packages(:retired).id, 0 ].each do |id|
        post payments_path, params: { package_id: id }
        assert_redirected_to new_payment_path
      end
    end
  end

  test "custom amounts earn a bonus from 500 baht" do
    sign_in @member
    { 50 => 50, 499 => 499, 500 => 550, 590 => 649, 1000 => 1200, 10_000 => 12_000 }.each do |amount, credits|
      post payments_path, params: { amount: amount }
      assert_equal [ amount, credits ], @member.transactions.order(:id).last.then { [ it.amount, it.credits ] }
    end
  end

  test "custom amounts outside 50 to 10,000 baht are refused" do
    sign_in @member
    assert_no_difference -> { Transaction.count } do
      [ "", "abc", "-100", "49", "10001" ].each do |amount|
        post payments_path, params: { amount: amount }
        assert_redirected_to payments_path
      end
    end
  end

  test "payments are switched off in production without a PromptPay ID" do
    sign_in @member
    with_env("PROMPTPAY_ID" => nil) do
      in_production do
        assert_no_difference -> { Transaction.count } do
          post payments_path, params: { package_id: packages(:basic).id }
        end
      end
    end
    assert_redirected_to payments_path
  end

  test "shows the QR code and the seconds left" do
    sign_in @member
    get payment_path(transactions(:pending))

    assert_response :success
    assert_select "img[src^='data:image/png;base64,']"
    remaining = css_select("[data-controller=payment-status]").sole["data-payment-status-remaining-value"].to_i
    assert_includes (13.minutes.to_i..14.minutes.to_i), remaining
  end

  test "settled transactions no longer show a QR code" do
    sign_in @member
    [ :stale, :confirmed ].each do |name|
      get payment_path(transactions(name))
      assert_redirected_to payments_path
    end
  end

  test "other members' transactions are out of reach" do
    sign_in @member
    other = transactions(:line_pending)

    [ -> { get payment_path(other) }, -> { get check_status_payment_path(other) }, -> { patch cancel_payment_path(other) } ].each do |request|
      request.call
      assert_redirected_to payments_path
    end
    assert other.reload.pending?
  end

  test "check_status reports each state" do
    sign_in @member

    assert_equal "pending", status_of(:pending)["status"]
    assert_equal "expired", status_of(:stale)["status"]

    # Confirmed by someone else while the page was open.
    PaymentVerificationService.manual_confirm(transactions(:pending).id)
    assert_equal({ "status" => "confirmed", "redirect_url" => payments_path }, status_of(:pending).slice("status", "redirect_url"))
  end

  test "cancels a pending transaction" do
    sign_in @member
    patch cancel_payment_path(transactions(:pending))

    assert_redirected_to payments_path
    assert transactions(:pending).reload.cancelled?
    assert_equal "cancelled", status_of(:pending)["status"]
  end

  test "history lists the member's own transactions, 20 a page" do
    20.times { @member.transactions.create!(amount: 50, credits: 50) }
    sign_in @member

    get history_payments_path
    assert_response :success
    assert_select "tbody tr", count: 20
    get history_payments_path(page: 2)
    assert_select "tbody tr", count: 3
    assert_not_includes response.body, "PAY-LINE"
  end

  private

  def status_of(name)
    get check_status_payment_path(transactions(name))
    assert_response :success
    response.parsed_body
  end
end
