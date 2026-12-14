module Trail
  # A pixel texture tiled along the phase trail. Each skin's paving is one SVG pattern, painted by its CSS.
  class Paving < Sprites::Sprite
    def initialize(rows:, palette:, scale:)
      super(name: "paving-#{palette.skin}", label: '', rows: rows, palette: palette)
      @scale = scale
    end

    def to_pattern
      %(<pattern id="#{name}" patternUnits="userSpaceOnUse" viewBox="0 0 #{width} #{height}" ) +
        %(width="#{width * scale}" height="#{height * scale}">#{rects}</pattern>)
    end

    private

    attr_reader :scale

    COBBLES = new(scale: 1, palette: Sprites::Palette.new(skin: 'guide', attribute: 'class', paints: { 'c' => 'pave-cobble' }),
                  rows: %w[
                    .ccccccc...ccc..
                    ccccccccc.ccccc.
                    ccccccccc.ccccc.
                    ccccccccc.ccccc.
                    .ccccccc...ccc..
                    ................
                    c...cccc...ccccc
                    cc.cccccc.cccccc
                    cc.cccccc.cccccc
                    cc.cccccc.cccccc
                    c...cccc...ccccc
                    ................
                  ])

    DIRT = new(scale: 4, palette: Sprites::PIONEER_PALETTE,
               rows: %w[
                 DDDDdDDDDDsDDDDDDdDD
               ])
  end
end
