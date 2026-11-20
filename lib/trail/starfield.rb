module Trail
  class Starfield
    TINTS = %w[#efe6c8 #efe6c8 #efe6c8 #cfdcff #f6d9a0].freeze
    GRID = 2
    MARGIN = 6

    attr_reader :width, :height, :count, :seed, :bright_share

    def initialize(width:, height:, count:, seed:, bright_share:)
      @width = width
      @height = height
      @count = count
      @seed = seed
      @bright_share = bright_share
    end

    def to_svg
      random = Random.new(seed)
      stars = Array.new(count) { star(random) }.join
      %(<svg xmlns="http://www.w3.org/2000/svg" width="#{width}" height="#{height}" shape-rendering="crispEdges">#{stars}</svg>)
    end

    def to_data_uri
      "data:image/svg+xml;base64,#{[to_svg].pack('m0')}"
    end

    private

    def star(random)
      x = snap(random.rand(width - MARGIN))
      y = snap(random.rand(height - MARGIN))
      tint = TINTS.sample(random: random)
      return pixel(x, y, GRID, tint, random.rand(0.25..0.5)) unless random.rand < bright_share
      return cross(x, y, tint) if random.rand < 0.25

      pixel(x, y, 2 * GRID, tint, random.rand(0.55..0.8))
    end

    def cross(x, y, tint)
      arms = [[x + GRID, y], [x, y + GRID], [x + 2 * GRID, y + GRID], [x + GRID, y + 2 * GRID]]
      arms.map { |ax, ay| pixel(ax, ay, GRID, tint, 0.45) }.join + pixel(x + GRID, y + GRID, GRID, tint, 0.95)
    end

    def pixel(x, y, size, tint, opacity)
      %(<rect x="#{x}" y="#{y}" width="#{size}" height="#{size}" fill="#{tint}" fill-opacity="#{opacity.round(2)}"/>)
    end

    def snap(value)
      value - (value % GRID)
    end
  end
end
