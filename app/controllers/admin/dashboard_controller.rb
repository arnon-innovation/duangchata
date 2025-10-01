class Admin::DashboardController < ApplicationController
  before_action :require_admin

  def index
    # Overall Stats
    @total_members = Member.count
    @total_transactions = Transaction.count
    @total_revenue = Transaction.paid.sum(:amount)
    @pending_transactions = Transaction.pending.count

    # Today's Stats
    @today_members = Member.where("created_at >= ?", Time.current.beginning_of_day).count
    @today_transactions = Transaction.paid.where("paid_at >= ?", Time.current.beginning_of_day).count
    @today_revenue = Transaction.paid.where("paid_at >= ?", Time.current.beginning_of_day).sum(:amount)

    # Recent Data
    @recent_transactions = Transaction.includes(:member).order(created_at: :desc).limit(10)
    @recent_members = Member.order(created_at: :desc).limit(5)

    # Charts Data
    @revenue_chart = revenue_by_day(30)
    @package_stats = package_statistics
    @credit_distribution = credit_distribution
  end

  def stats
    # Detailed statistics
    @monthly_revenue = revenue_by_month(12)
    @member_growth = member_growth(12)
    @popular_packages = Package.joins(:transactions)
                               .select("packages.*, COUNT(transactions.id) as transaction_count, SUM(transactions.amount) as total_revenue")
                               .group("packages.id")
                               .order("transaction_count DESC")
  end

  def transactions
    @transactions = Transaction.includes(:member)
                               .order(created_at: :desc)
                               .page(params[:page])
                               .per(50)

    # Filters
    if params[:status].present?
      @transactions = @transactions.where(status: params[:status])
    end

    if params[:date_from].present?
      @transactions = @transactions.where("created_at >= ?", params[:date_from])
    end

    if params[:date_to].present?
      @transactions = @transactions.where("created_at <= ?", params[:date_to])
    end
  end

  private

  def require_admin
    # Simple admin check - ในโปรดักชั่นควรมีระบบ authentication ที่ดีกว่า
    unless current_member&.email&.ends_with?("@ounrakfate.com")
      flash[:error] = "Access denied"
      redirect_to root_path
    end
  end

  def revenue_by_day(days)
    Transaction.paid
               .where("paid_at >= ?", days.days.ago)
               .group("DATE(paid_at)")
               .sum(:amount)
               .transform_keys { |date| date.strftime("%d/%m") }
  end

  def revenue_by_month(months)
    Transaction.paid
               .where("paid_at >= ?", months.months.ago)
               .group("DATE_TRUNC('month', paid_at)")
               .sum(:amount)
               .transform_keys { |date| date.strftime("%m/%Y") }
  end

  def member_growth(months)
    Member.where("created_at >= ?", months.months.ago)
          .group("DATE_TRUNC('month', created_at)")
          .count
          .transform_keys { |date| date.strftime("%m/%Y") }
  end

  def package_statistics
    Package.joins(:transactions)
           .where(transactions: { status: "paid" })
           .select("packages.name, COUNT(transactions.id) as count")
           .group("packages.name")
           .order("count DESC")
           .map { |p| [ p.name, p.count ] }
           .to_h
  end

  def credit_distribution
    {
      "ไม่มีเครดิต" => Member.where("credits = 0 OR credits IS NULL").count,
      "1-5 เครดิต" => Member.where("credits >= 1 AND credits <= 5").count,
      "6-10 เครดิต" => Member.where("credits >= 6 AND credits <= 10").count,
      "11-20 เครดิต" => Member.where("credits >= 11 AND credits <= 20").count,
      "21+ เครดิต" => Member.where("credits > 20").count
    }
  end
end
