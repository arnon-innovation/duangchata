require_relative "birth"

module Duangchata
  # A Human Design chart: the sky at birth and when the Sun was 88 degrees earlier, read
  # through the 64 hexagrams of the I Ching.
  #
  # Human Design's texts and the names of its crosses belong to their authors. This class
  # calculates the chart and names the gates by their I Ching hexagrams only.
  class HumanDesign
    # Gates in the order the Sun meets them, from 2 degrees of Aquarius.
    WHEEL = [
      41, 19, 13, 49, 30, 55, 37, 63, 22, 36, 25, 17, 21, 51, 42, 3, 27, 24, 2, 23, 8, 20, 16, 35, 45, 12, 15, 52, 39, 53, 62, 56,
      31, 33, 7, 4, 29, 59, 40, 64, 47, 6, 46, 18, 48, 57, 32, 50, 28, 44, 1, 43, 14, 34, 9, 5, 26, 11, 10, 58, 38, 54, 61, 60
    ].freeze
    WHEEL_START = 302.0
    GATE = 360 / 64.0
    DESIGN_ARC = 88

    BODIES = %i[sun earth north_node south_node moon mercury venus mars jupiter saturn uranus neptune pluto].freeze

    CENTERS = {
      head: [ 61, 63, 64 ], ajna: [ 4, 11, 17, 24, 43, 47 ], throat: [ 8, 12, 16, 20, 23, 31, 33, 35, 45, 56, 62 ],
      g: [ 1, 2, 7, 10, 13, 15, 25, 46 ], heart: [ 21, 26, 40, 51 ], spleen: [ 18, 28, 32, 44, 48, 50, 57 ],
      sacral: [ 3, 5, 9, 14, 27, 29, 34, 42, 59 ], solar_plexus: [ 6, 22, 30, 36, 37, 49, 55 ],
      root: [ 19, 38, 39, 41, 52, 53, 54, 58, 60 ]
    }.freeze
    CENTER_OF = CENTERS.flat_map { |center, gates| gates.map { |gate| [ gate, center ] } }.to_h.freeze
    MOTORS = %i[heart sacral solar_plexus root].freeze

    CHANNELS = [
      [ 1, 8 ], [ 2, 14 ], [ 3, 60 ], [ 4, 63 ], [ 5, 15 ], [ 6, 59 ], [ 7, 31 ], [ 9, 52 ], [ 10, 20 ], [ 10, 34 ], [ 10, 57 ],
      [ 11, 56 ], [ 12, 22 ], [ 13, 33 ], [ 16, 48 ], [ 17, 62 ], [ 18, 58 ], [ 19, 49 ], [ 20, 34 ], [ 20, 57 ], [ 21, 45 ],
      [ 23, 43 ], [ 24, 61 ], [ 25, 51 ], [ 26, 44 ], [ 27, 50 ], [ 28, 38 ], [ 29, 46 ], [ 30, 41 ], [ 32, 54 ], [ 34, 57 ],
      [ 35, 36 ], [ 37, 40 ], [ 39, 55 ], [ 42, 53 ], [ 47, 64 ]
    ].freeze

    STRATEGIES = {
      generator: "รอตอบสนองต่อสิ่งที่เข้ามา", manifesting_generator: "รอตอบสนอง แล้วบอกคนรอบตัวก่อนลงมือ",
      manifestor: "บอกคนที่เกี่ยวข้องก่อนลงมือ", projector: "รอคำเชิญหรือการยอมรับ", reflector: "รอให้ครบรอบดวงจันทร์ก่อนตัดสินใจเรื่องใหญ่"
    }.freeze
    DEFINITIONS = %i[none single split triple_split quadruple_split].freeze
    ANGLES = {
      right: %w[1/3 1/4 2/4 2/5 3/5 3/6 4/6], juxtaposition: %w[4/1], left: %w[5/1 5/2 6/2 6/3]
    }.freeze

    # Hexagram names from the I Ching, King Wen order, with our own Thai wording.
    HEXAGRAMS = [
      %w[乾 พลังริเริ่ม], %w[坤 การรองรับ], %w[屯 ความยากในช่วงแรก], %w[蒙 ความเยาว์], %w[需 การรอคอย], %w[訟 ความขัดแย้ง], %w[師 การนำหมู่คณะ],
      %w[比 การรวมกลุ่ม], %w[小畜 การสะสมทีละน้อย], %w[履 การวางตัว], %w[泰 ความสงบสุข], %w[否 ความติดขัด], %w[同人 มิตรสหาย], %w[大有 ความมั่งมี],
      %w[謙 ความถ่อมตน], %w[豫 ความกระตือรือร้น], %w[隨 การติดตาม], %w[蠱 การแก้ไขสิ่งเสื่อม], %w[臨 การเข้าใกล้], %w[觀 การพินิจ], %w[噬嗑 การตัดปัญหา],
      %w[賁 ความสง่างาม], %w[剝 การหลุดร่วง], %w[復 การหวนคืน], %w[無妄 ความบริสุทธิ์ใจ], %w[大畜 การสะสมครั้งใหญ่], %w[頤 การหล่อเลี้ยง], %w[大過 ภาระเกินกำลัง],
      %w[坎 ห้วงน้ำลึก], %w[離 เปลวไฟ], %w[咸 แรงดึงดูด], %w[恆 ความยั่งยืน], %w[遯 การถอยห่าง], %w[大壯 พลังยิ่งใหญ่], %w[晉 ความก้าวหน้า],
      %w[明夷 แสงที่ถูกบดบัง], %w[家人 ครอบครัว], %w[睽 ความแตกต่าง], %w[蹇 อุปสรรค], %w[解 การปลดปล่อย], %w[損 การลดทอน], %w[益 การเพิ่มพูน],
      %w[夬 การตัดสินใจเด็ดขาด], %w[姤 การพบพาน], %w[萃 การชุมนุม], %w[升 การเติบโต], %w[困 ความอับจน], %w[井 บ่อน้ำ], %w[革 การปฏิวัติ],
      %w[鼎 หม้อสามขา], %w[震 ฟ้าร้อง], %w[艮 ความนิ่ง], %w[漸 การพัฒนาทีละขั้น], %w[歸妹 การออกเรือน], %w[豐 ความบริบูรณ์], %w[旅 ผู้เดินทาง],
      %w[巽 สายลมอ่อน], %w[兌 ความเบิกบาน], %w[渙 การสลาย], %w[節 ขอบเขต], %w[中孚 ความจริงภายใน], %w[小過 เรื่องเล็กน้อย], %w[既濟 สำเร็จแล้ว], %w[未濟 ยังไม่สำเร็จ]
    ].freeze

    # Where a longitude falls on the wheel. Each gate has 6 lines, each line 6 colors, each
    # color 6 tones and each tone 5 bases.
    def self.activation(longitude)
      position = (longitude - WHEEL_START) % 360 / GATE
      gate = WHEEL[position.floor]
      parts = [ 6, 6, 6, 5 ].map do |size|
        position = position % 1 * size
        position.floor + 1
      end
      { gate: gate, line: parts[0], color: parts[1], tone: parts[2], base: parts[3] }
    end

    def self.hexagram(gate)
      chinese, thai = HEXAGRAMS.fetch(gate - 1)
      { gate: gate, chinese: chinese, thai: thai }
    end

    def initialize(birth)
      @birth = birth
    end

    def to_h
      {
        type: type, strategy: STRATEGIES[type], authority: authority, profile: profile, definition: definition,
        design_time: Astronomy.time_at(design_day),
        personality: personality, design: design,
        gates: gates.map { |gate| self.class.hexagram(gate) },
        channels: channels, defined_centers: defined_centers, open_centers: CENTERS.keys - defined_centers,
        cross: cross, variables: variables
      }
    end

    # The sky at birth.
    def personality
      @personality ||= activations(@birth.julian_day)
    end

    # The sky when the Sun was 88 degrees before its place at birth, about three months earlier.
    def design
      @design ||= activations(design_day)
    end

    def design_day
      @design_day ||= Astronomy.sun_at((Astronomy.longitude(:sun, @birth.julian_day) - DESIGN_ARC) % 360, @birth.julian_day - 89)
    end

    def gates
      @gates ||= (personality.values + design.values).map { |activation| activation[:gate] }.uniq.sort
    end

    def channels
      @channels ||= CHANNELS.select { |pair| (pair - gates).empty? }
    end

    def defined_centers
      @defined_centers ||= CENTERS.keys & links.flatten
    end

    def type
      return :reflector if defined_centers.empty?

      driven = motor_reaches_throat?
      return driven ? :manifesting_generator : :generator if defined_centers.include?(:sacral)

      driven ? :manifestor : :projector
    end

    # The first of these that is defined decides.
    def authority
      if defined_centers.empty? then :lunar
      elsif defined_centers.include?(:solar_plexus) then :emotional
      elsif defined_centers.include?(:sacral) then :sacral
      elsif defined_centers.include?(:spleen) then :splenic
      elsif defined_centers.include?(:heart) then type == :manifestor ? :ego_manifested : :ego_projected
      elsif defined_centers.include?(:g) then :self_projected
      else :mental
      end
    end

    def profile
      "#{personality[:sun][:line]}/#{design[:sun][:line]}"
    end

    # How many separate groups the defined centres form.
    def definition
      DEFINITIONS[groups.size]
    end

    def cross
      {
        gates: [ personality[:sun], personality[:earth], design[:sun], design[:earth] ].map { |activation| activation[:gate] },
        angle: ANGLES.find { |_, profiles| profiles.include?(profile) }&.first
      }
    end

    private

    def activations(jd)
      longitudes = (BODIES - %i[earth north_node south_node]).to_h { |body| [ body, Astronomy.longitude(body, jd) ] }
      longitudes[:earth] = longitudes[:sun] + 180
      longitudes[:north_node] = Astronomy.longitude(:true_node, jd)
      longitudes[:south_node] = longitudes[:north_node] + 180
      BODIES.to_h { |body| [ body, self.class.activation(longitudes[body]) ] }
    end

    def links
      @links ||= channels.map { |pair| pair.map { |gate| CENTER_OF.fetch(gate) } }
    end

    def groups
      @groups ||= links.each_with_object([]) do |link, found|
        touching = found.select { |group| group.intersect?(link) }
        found.replace(found - touching << (touching.flatten | link))
      end
    end

    def motor_reaches_throat?
      groups.any? { |group| group.include?(:throat) && group.intersect?(MOTORS) }
    end

    # The four arrows: tones 1 to 3 point left, 4 to 6 right.
    def variables
      { digestion: design[:sun], environment: design[:north_node], motivation: personality[:sun], perspective: personality[:north_node] }
        .transform_values { |place| { color: place[:color], tone: place[:tone], arrow: place[:tone] <= 3 ? :left : :right } }
    end
  end
end
