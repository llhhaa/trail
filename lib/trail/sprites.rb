module Trail
  module Sprites
    PALETTE = {
      "k" => "#2b1d14",
      "w" => "#efe3c4",
      "s" => "#c8b78f",
      "b" => "#a06a3b",
      "B" => "#5c3a1f",
      "h" => "#e0b33a",
      "o" => "#a86f43",
      "O" => "#6e4528",
      "n" => "#f2ead2",
      "f" => "#f0b44c",
      "p" => "#d8cfb6",
      "m" => "#b07a45",
      "g" => "#6f9a55",
      "G" => "#476b37",
      "u" => "#3f7fb5",
      "U" => "#9cc8e6",
      "d" => "#9a7448",
      "D" => "#5b4630",
      "M" => "#efe6c8",
      "c" => "#cfc39f",
      "v" => "#1f2550",
      "V" => "#3a4380",
      "q" => "#152620",
      "Q" => "#2a4733",
      "y" => "#4c7a4f",
      "r" => "#9a6a48"
    }.freeze

    # How pixel characters are painted: pioneer uses fixed fills, the guide classes its CSS colours, icons currentColor.
    class Palette
      attr_reader :skin

      def initialize(attribute:, paints:, skin: nil)
        @skin = skin
        @attribute = attribute
        @paints = paints.freeze
      end

      def keys
        paints.keys
      end

      def paint(char)
        %(#{attribute}="#{paints.fetch(char)}")
      end

      private

      attr_reader :attribute, :paints
    end

    PIONEER_PALETTE = Palette.new(skin: "pioneer", attribute: "fill", paints: PALETTE)
    GUIDE_PALETTE = Palette.new(skin: "guide", attribute: "class",
                                paints: { "k" => "px-ink", "l" => "px-light", "f" => "px-flame" })
    ICON_PALETTE = Palette.new(attribute: "fill", paints: { "k" => "currentColor" })

    class Sprite
      attr_reader :name, :label, :rows, :palette

      def initialize(name:, label:, rows:, palette: PIONEER_PALETTE)
        @name = name
        @label = label
        @rows = rows
        @palette = palette
      end

      def width
        rows.first.length
      end

      def height
        rows.length
      end

      def to_svg(scale: 4)
        <<~SVG.chomp
          <svg class="sprite sprite--#{name}"#{skin_attribute} viewBox="0 0 #{width} #{height}" width="#{width * scale}" height="#{height * scale}" shape-rendering="crispEdges" role="img" aria-label="#{label}">#{rects}</svg>
        SVG
      end

      def to_data_uri(scale: 4)
        svg = %(<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 #{width} #{height}" width="#{width * scale}" height="#{height * scale}" shape-rendering="crispEdges">#{rects}</svg>)
        "data:image/svg+xml;base64,#{[svg].pack('m0')}"
      end

      private

      def skin_attribute
        palette.skin ? %( data-skin="#{palette.skin}") : ""
      end

      def rects
        rows.each_with_index.map { |row, y| row_rects(row, y) }.join
      end

      def row_rects(row, y)
        x = 0
        row.chars.chunk_while { |a, b| a == b }.filter_map do |run|
          start = x
          x += run.size
          next if run.first == "."

          %(<rect x="#{start}" y="#{y}" width="#{run.size}" height="1" #{palette.paint(run.first)}/>)
        end.join
      end
    end

    WAGON = Sprite.new(name: "wagon", label: "Wagon: in progress", rows: %w[
      ................................
      ....kkkkkkkkkkk.................
      ...kwwswwwswwwwk................
      ..kwwwswwwswwwwwk...............
      ..kwwwswwwswwwwwk...............
      ..kwwwswwwswwwwwk...........n..n
      ..kwwwswwwswwwwwk...........OOOO
      .BBBBBBBBBBBBBBBBBB..oooooooOOkO
      .BbbbbbbbbbbbbbbbbBkkoooooooOOOO
      .BBBBBBBBBBBBBBBBBB..ooooooooOO.
      ...bbbbb....bbbbb....oooooooo...
      ..bB.B.Bb..bB.B.Bb....oO...oO...
      ..b.BhB.b..b.BhB.b....oO...oO...
      ..bB.B.Bb..bB.B.Bb....oO...oO...
      ...bbbbb....bbbbb.....kk...kk...
      ................................
    ])

    WAITING = Sprite.new(name: "wagon-waiting", label: "Wagon: waiting", rows: WAGON.rows)

    SIGNPOST = Sprite.new(name: "signpost", label: "Signpost: not started", rows: %w[
      ................
      .......BB.......
      ..kkkkkkkkkkk...
      ..kmmmmmmmmmmk..
      ..kmmmmmmmmmmmk.
      ..kmmmmmmmmmmk..
      ..kkkkkkkkkkk...
      .......BB.......
      ...kkkkkkkkkkk..
      ..kmmmmmmmmmmk..
      .kmmmmmmmmmmmk..
      ..kmmmmmmmmmmk..
      ...kkkkkkkkkkk..
      .......BB.......
      .....gGBBGg.....
      ...gGgGggGgGg...
    ])

    FLAG = Sprite.new(name: "flag", label: "Flag: done", rows: %w[
      ....k...........
      ....pkkkkkkk....
      ....pkffffffkk..
      ....pkffffffffk.
      ....pkffffffkk..
      ....pkkkkkkk....
      ....p...........
      ....p...........
      ....p...........
      ....p...........
      ....p...........
      ....p...........
      ....p...........
      ..ddpdd.........
      .dDddDddd.......
      dDdddDddddDd....
    ])

    RIVER = Sprite.new(name: "river", label: "River crossing with a broken wheel: blocked", rows: %w[
      ................
      ................
      ......mmm.......
      ....mm.b.mm.....
      ...m...b........
      ..m.b..b..b.....
      ..m..b.b.b......
      .m....bhb....b..
      .mbbbbhhhbbb..b.
      .m....bhb.......
      uUUuuUUUUUuuuUUu
      uuuuuuuuuuuuuuuu
      uuuUUuuuuuuUUuuu
      uuuuuuuuuuuuuuuu
      uUUuuuuuUUuuuuuu
      uuuuuuuuuuuuuuuu
    ])

    FADED_TRACKS = Sprite.new(name: "tracks", label: "Faded tracks: skipped", rows: %w[
      ................
      ................
      ................
      ................
      ................
      ................
      ................
      ..........g.....
      ....g....gG.....
      dddd.ddd..dd.d..
      dddd.ddd..dd.d..
      ........gG......
      .dddd..dd.ddd..d
      .dddd..dd.ddd..d
      ...gG.......g...
      ................
    ])

    OX = Sprite.new(name: "ox", label: "Ox", rows: %w[
      ........
      .s......
      .ss.....
      ..sssOOO
      ...sOooo
      .kkOoooo
      kOOOoooo
      .kkOokoo
      ...Ooooo
      ...Ooooo
      ...Occcc
      ..Occccc
      ..Occkcc
      ..Occccc
      ...Occcc
      ....OOOO
    ].map { |half| half + half.reverse })

    BY_STATUS = {
      "todo" => SIGNPOST,
      "active" => WAGON,
      "blocked" => RIVER,
      "done" => FLAG,
      "skipped" => FADED_TRACKS
    }.freeze

    ALL = (BY_STATUS.values + [OX]).freeze

    LANTERN_LIT = Sprite.new(name: "lantern-lit", label: "Lantern: in progress", palette: GUIDE_PALETTE, rows: %w[
      ....kk....
      ..kkkkkk..
      kkkkkkkkkk
      .kllllllk.
      .kllllllk.
      .kllffllk.
      .kllffllk.
      ..kllllk..
      ...kkkk...
      ....kk....
      ...kkkk...
      ....kk....
    ])

    LANTERN_UNLIT = Sprite.new(name: "lantern-unlit", label: "Lantern: resume here", palette: GUIDE_PALETTE, rows: %w[
      ....kk....
      ..kkkkkk..
      kkkkkkkkkk
      .k......k.
      .k......k.
      .k......k.
      .k......k.
      ..k....k..
      ...kkkk...
      ....kk....
      ...kkkk...
      ....kk....
    ])

LANTERNS = [LANTERN_LIT, LANTERN_UNLIT].freeze

THEME_ICONS = {
  "pioneer" => Sprite.new(name: "icon-pioneer", label: "Pioneer", palette: ICON_PALETTE, rows: %w[
    ..........
    ..kkkkkk..
    .k..kk..k.
    .k..kk..k.
    .k..kk..k.
    kkkkkkkkkk
    kkkkkkkkkk
    .kk....kk.
    .kk....kk.
    ..........
  ]),
  "night" => Sprite.new(name: "icon-night", label: "Night", palette: ICON_PALETTE, rows: %w[
    ....kkk...
    ..kkkk....
    .kkkk.....
    .kkk......
    .kkk......
    .kkk......
    .kkk......
    .kkkk.....
    ..kkkk....
    ....kkk...
  ]),
  "paper" => Sprite.new(name: "icon-paper", label: "Paper", palette: ICON_PALETTE, rows: %w[
    ....kk....
    .k..kk..k.
    ..k....k..
    ...kkkk...
    kk.kkkk.kk
    kk.kkkk.kk
    ...kkkk...
    ..k....k..
    .k..kk..k.
    ....kk....
  ])
}.freeze

    def self.for(status)
      BY_STATUS.fetch(status)
    end
  end
end
