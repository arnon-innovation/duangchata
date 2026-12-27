require_relative "moment"

module OunrakFate
  module Chinese
    # Purple Star astrology (紫微斗數): stars placed in twelve palaces by the lunar date and hour.
    class ZiWei
      PALACES = {
        "命宮" => "ชะตา", "兄弟" => "พี่น้อง", "夫妻" => "คู่ครอง", "子女" => "บุตร", "財帛" => "การเงิน", "疾厄" => "สุขภาพ",
        "遷移" => "การเดินทาง", "僕役" => "มิตรและบริวาร", "官祿" => "การงาน", "田宅" => "ที่อยู่อาศัย", "福德" => "ความสุข", "父母" => "พ่อแม่"
      }.freeze
      BUREAUS = { 4 => [ "水二局", 2 ], 0 => [ "木三局", 3 ], 3 => [ "金四局", 4 ], 2 => [ "土五局", 5 ], 1 => [ "火六局", 6 ] }.freeze

      # Steps from 紫微, against the order of the branches, and from 天府, along it.
      ZI_WEI_GROUP = { "紫微" => 0, "天機" => 1, "太陽" => 3, "武曲" => 4, "天同" => 5, "廉貞" => 8 }.freeze
      TIAN_FU_GROUP = { "天府" => 0, "太陰" => 1, "貪狼" => 2, "巨門" => 3, "天相" => 4, "天梁" => 5, "七殺" => 6, "破軍" => 10 }.freeze

      # By year stem: the stars that become 祿, 權, 科 and 忌.
      CHANGES = %w[祿 權 科 忌].freeze
      CHANGING_STARS = [
        %w[廉貞 破軍 武曲 太陽], %w[天機 天梁 紫微 太陰], %w[天同 天機 文昌 廉貞], %w[太陰 天同 天機 巨門], %w[貪狼 太陰 右弼 天機],
        %w[武曲 貪狼 天梁 文曲], %w[太陽 武曲 太陰 天同], %w[巨門 太陽 文曲 文昌], %w[天梁 紫微 左輔 武曲], %w[破軍 巨門 太陰 貪狼]
      ].freeze
      WEALTH = [ 2, 3, 5, 6, 5, 6, 8, 9, 11, 0 ].freeze
      NOBLES = [ [ 1, 7 ], [ 0, 8 ], [ 11, 9 ], [ 11, 9 ], [ 1, 7 ], [ 0, 8 ], [ 1, 7 ], [ 6, 2 ], [ 3, 5 ], [ 3, 5 ] ].freeze

      # The star that stands for the person, by life palace, and for the body, by year branch.
      LIFE_MASTERS = %w[貪狼 巨門 祿存 文曲 廉貞 武曲 破軍 武曲 廉貞 文曲 祿存 巨門].freeze
      BODY_MASTERS = %w[火星 天相 天梁 天同 文昌 天機].freeze

      def initialize(birth, gender:, **options)
        raise ArgumentError, "gender must be :male or :female" unless BaZi::GENDERS.include?(gender)

        @gender = gender
        @moment = Moment.new(birth, **options)
        @lunar = @moment.lunar
        @hour = @moment.hour_branch
        @year = Pillar.new(@lunar.year - 4)
      end

      def to_h
        {
          lunar_date: @lunar.to_h,
          year: @year.to_s,
          hour: BRANCHES[@hour],
          bureau: bureau.first,
          life_palace: BRANCHES[life],
          body_palace: BRANCHES[body],
          life_master: LIFE_MASTERS[life],
          body_master: BODY_MASTERS[@year.branch % 6],
          palaces: palaces
        }
      end

      def palaces
        PALACES.each_with_index.map do |(name, meaning), index|
          branch = (life - index) % 12
          {
            name: name, meaning: meaning, branch: BRANCHES[branch], stem: STEMS[stem_of(branch)], body: branch == body,
            major_stars: stars_in(major_stars, branch), minor_stars: stars_in(minor_stars, branch), ages: decade(index)
          }
        end
      end

      private

      # A leap month counts as the month before it up to day 15, and as the next one after that.
      def month
        @lunar.leap && @lunar.day > 15 ? @lunar.month % 12 + 1 : @lunar.month
      end

      def life = (2 + month - 1 - @hour) % 12
      def body = (2 + month - 1 + @hour) % 12

      def stem_of(branch)
        (@year.stem % 5 * 2 + 2 + (branch - 2) % 12) % 10
      end

      def bureau
        BUREAUS.fetch(Pillar.from(stem: stem_of(life), branch: life).sound.last)
      end

      def zi_wei
        size = bureau.last
        rounds = (@lunar.day / size.to_f).ceil
        extra = rounds * size - @lunar.day
        (1 + rounds + (extra.odd? ? -extra : extra)) % 12
      end

      def major_stars
        @major_stars ||= begin
          tian_fu = 4 - zi_wei
          ZI_WEI_GROUP.transform_values { |steps| (zi_wei - steps) % 12 }
            .merge(TIAN_FU_GROUP.transform_values { |steps| (tian_fu + steps) % 12 })
        end
      end

      def minor_stars
        @minor_stars ||= begin
          group = @year.branch % 4
          wealth = WEALTH[@year.stem]
          {
            "左輔" => 4 + month - 1, "右弼" => 10 - (month - 1), "文昌" => 10 - @hour, "文曲" => 4 + @hour,
            "天魁" => NOBLES[@year.stem].first, "天鉞" => NOBLES[@year.stem].last,
            "祿存" => wealth, "擎羊" => wealth + 1, "陀羅" => wealth - 1,
            "火星" => [ 2, 3, 1, 9 ][group] + @hour, "鈴星" => [ 10, 10, 3, 10 ][group] + @hour,
            "地空" => 11 - @hour, "地劫" => 11 + @hour, "天馬" => [ 2, 11, 8, 5 ][group]
          }.transform_values { |branch| branch % 12 }
        end
      end

      def stars_in(stars, branch)
        stars.filter_map do |name, position|
          next unless position == branch

          change = CHANGING_STARS[@year.stem].index(name)
          { name: name, change: change && CHANGES[change] }
        end
      end

      # The ten years each palace leads, by Chinese age (one at birth).
      def decade(index)
        forward = @year.yang? == (@gender == :male)
        steps = forward ? -index % 12 : index
        first = bureau.last + 10 * steps
        (first..first + 9)
      end
    end
  end
end
