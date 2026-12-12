module Trail
  # The guide masthead's skyline: mansard blocks standing on the masthead rule, with a few windows lit.
  module Facade
    WIDTH = 960
    HEIGHT = 64
    WINDOW_PITCH = { x: 10, y: 12 }.freeze

    # One block: a wall with a grid of windows under a mansard roof and chimney, or a flat cornice.
    Building = Data.define(:x, :width, :wall, :roof) do
      def to_svg(lit)
        [*roof_svgs, wall_svg, *windows.map { |cell| window_svg(*cell, lit.include?(cell)) }].join
      end

      def windows
        (0...rows).to_a.product((0...columns).to_a)
      end

      def height
        wall + roof + (roof.zero? ? 2 : 4)
      end

      private

      def top = HEIGHT - wall
      def left = x + 1
      def inner = width - 2
      def columns = (inner - 4) / WINDOW_PITCH[:x]
      def rows = (wall - 10) / WINDOW_PITCH[:y]
      def first_window_x = left + ((inner - ((columns * WINDOW_PITCH[:x]) - 6)) / 2)

      def wall_svg
        rect('facade-wall', left, top, inner, wall)
      end

      def roof_svgs
        return [rect('facade-cornice', left, top - 2, inner, 2)] if roof.zero?

        peak = top - roof
        [
          rect('facade-chimney', left + inner - 14, peak - 4, 4, roof + 4),
          %(<polygon class="facade-roof" points="#{left},#{top} #{left + 4},#{peak} #{left + inner - 4},#{peak} #{left + inner},#{top}"/>)
        ]
      end

      def window_svg(row, col, lit)
        css = lit ? 'facade-window facade-window--lit' : 'facade-window'
        rect(css, first_window_x + (col * WINDOW_PITCH[:x]), top + 6 + (row * WINDOW_PITCH[:y]), 4, 6)
      end

      def rect(css, rect_x, rect_y, rect_width, rect_height)
        %(<rect class="#{css}" x="#{rect_x}" y="#{rect_y}" width="#{rect_width}" height="#{rect_height}"/>)
      end
    end

    BLOCKS = [
      [64, 40, 10], [48, 32, 0], [80, 44, 12], [56, 36, 10], [72, 40, 0],
      [64, 46, 12], [48, 30, 8], [88, 42, 12], [56, 38, 0], [72, 44, 10],
      [64, 34, 10], [48, 40, 0], [80, 36, 12], [64, 42, 10], [56, 32, 0]
    ].freeze

    LIT = { 3 => [[0, 1]], 5 => [[1, 3]], 7 => [[0, 5]], 9 => [[1, 2]] }.freeze

    BUILDINGS = BLOCKS.each_with_object([]) do |(width, wall, roof), built|
      built << Building.new(x: built.sum(&:width), width:, wall:, roof:)
    end.freeze

    HATCH = %(<defs><pattern id="facade-hatch" width="3" height="4" patternUnits="userSpaceOnUse">) +
            %(<rect class="facade-hatch" width="1" height="4"/></pattern></defs>)

    SVG = (%(<svg class="facade" data-skin="guide" viewBox="0 0 #{WIDTH} #{HEIGHT}" ) +
           %(preserveAspectRatio="xMidYMax slice" shape-rendering="crispEdges" aria-hidden="true" focusable="false">) +
           HATCH +
           BUILDINGS.each_with_index.map { |building, i| building.to_svg(LIT.fetch(i, [])) }.join +
           '</svg>').freeze
  end
end
