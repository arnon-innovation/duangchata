module OunrakFate
  module Chinese
    STEMS = %w[甲 乙 丙 丁 戊 己 庚 辛 壬 癸].freeze
    BRANCHES = %w[子 丑 寅 卯 辰 巳 午 未 申 酉 戌 亥].freeze
    ANIMALS = %w[ชวด ฉลู ขาล เถาะ มะโรง มะเส็ง มะเมีย มะแม วอก ระกา จอ กุน].freeze
    # Each element feeds the next one and controls the one after that.
    ELEMENTS = %w[ไม้ ไฟ ดิน ทอง น้ำ].freeze

    # One of the sixty pairs of a heavenly stem and an earthly branch. 甲子 is number 0.
    class Pillar
      # Stems hidden in each branch, the main one first.
      HIDDEN = [ [ 9 ], [ 5, 9, 7 ], [ 0, 2, 4 ], [ 1 ], [ 4, 1, 9 ], [ 2, 6, 4 ], [ 3, 5 ], [ 5, 3, 1 ], [ 6, 8, 4 ], [ 7 ], [ 4, 7, 3 ], [ 8, 0 ] ].freeze
      BRANCH_ELEMENTS = [ 4, 2, 0, 0, 2, 1, 1, 2, 3, 3, 2, 4 ].freeze
      # The sound of each pair of pillars: [ name, element ].
      SOUNDS = [
        [ "海中金", 3 ], [ "爐中火", 1 ], [ "大林木", 0 ], [ "路旁土", 2 ], [ "劍鋒金", 3 ], [ "山頭火", 1 ],
        [ "澗下水", 4 ], [ "城頭土", 2 ], [ "白蠟金", 3 ], [ "楊柳木", 0 ], [ "泉中水", 4 ], [ "屋上土", 2 ],
        [ "霹靂火", 1 ], [ "松柏木", 0 ], [ "長流水", 4 ], [ "沙中金", 3 ], [ "山下火", 1 ], [ "平地木", 0 ],
        [ "壁上土", 2 ], [ "金箔金", 3 ], [ "覆燈火", 1 ], [ "天河水", 4 ], [ "大驛土", 2 ], [ "釵釧金", 3 ],
        [ "桑柘木", 0 ], [ "大溪水", 4 ], [ "沙中土", 2 ], [ "天上火", 1 ], [ "石榴木", 0 ], [ "大海水", 4 ]
      ].freeze

      attr_reader :number

      def self.from(stem:, branch:)
        new((6 * stem - 5 * branch) % 60)
      end

      def initialize(number)
        @number = number % 60
      end

      def stem = number % 10
      def branch = number % 12
      def yang? = number.even?
      def hidden = HIDDEN[branch]
      def stem_element = stem / 2
      def branch_element = BRANCH_ELEMENTS[branch]
      def sound = SOUNDS[number / 2]
      def +(steps) = Pillar.new(number + steps)
      def to_s = STEMS[stem] + BRANCHES[branch]

      def to_h
        {
          name: to_s, animal: ANIMALS[branch],
          stem_element: ELEMENTS[stem_element], branch_element: ELEMENTS[branch_element],
          yin_yang: yang? ? "หยาง" : "หยิน",
          sound: "#{sound.first} (#{ELEMENTS[sound.last]})"
        }
      end
    end
  end
end
