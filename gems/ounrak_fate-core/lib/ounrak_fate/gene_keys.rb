require_relative "human_design"

module OunrakFate
  # Gene Keys spheres: the same 64 gates as Human Design, read from eleven of its positions.
  #
  # The keys' own names and descriptions belong to Gene Keys Publishing, so each sphere carries
  # the key, the line and the I Ching hexagram it stands on.
  class GeneKeys
    SPHERES = {
      life_work: %i[personality sun], evolution: %i[personality earth], radiance: %i[design sun], purpose: %i[design earth],
      attraction: %i[design moon], iq: %i[personality venus], eq: %i[personality mars], sq: %i[design venus],
      core: %i[design mars], culture: %i[design jupiter], pearl: %i[personality jupiter]
    }.freeze
    # Three paths through the spheres. The core is also called the vocation, and the life's work the brand.
    SEQUENCES = {
      activation: %i[life_work evolution radiance purpose],
      venus: %i[purpose attraction iq eq sq core],
      pearl: %i[core culture life_work pearl]
    }.freeze

    def initialize(birth)
      @chart = HumanDesign.new(birth)
    end

    def to_h
      { spheres: spheres, sequences: SEQUENCES }
    end

    def spheres
      @spheres ||= SPHERES.transform_values do |side, body|
        place = @chart.public_send(side).fetch(body)
        opposite = HumanDesign::WHEEL[(HumanDesign::WHEEL.index(place[:gate]) + 32) % 64]
        { key: place[:gate], line: place[:line], hexagram: HumanDesign.hexagram(place[:gate]).slice(:chinese, :thai), partner: opposite }
      end
    end
  end
end
