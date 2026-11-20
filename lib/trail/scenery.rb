module Trail
  module Scenery
    MOON = Sprites::Sprite.new(name: "moon", label: "Moon", rows: %w[
      ................
      .......MM.......
      ....MMMMMMMM....
      ...MMMMMMMMMM...
      ..MMMMMMcMMMMM..
      ..MMMcMMcMMMMM..
      ..MMcccMMMMMMM..
      .MMMMcMMMMMMMMM.
      .MMMMMMMMMMMMMM.
      ..MMMMMMMccMMM..
      ..MMMMMMMMMMMM..
      ..MMMMMMMMMMMM..
      ...MMMMMMMMMM...
      ....MMMMMMMM....
      .......MM.......
      ................
    ])

    HILLS = Sprites::Sprite.new(name: "hills", label: "Distant hills", rows: %w[
      .....VVV........................................................................................
      ..VVVvvvVVV...............................VVVV..................................................
      .VvvvvvvvvvVV........VVVV..............VVVvvvvVV................................................
      VvvvvvvvvvvvvVVVVVVVVvvvvVVVV........VVvvvvvvvvvVV.............................................V
      vvvvvvvvvvvvvvvvvvvvvvvvvvvvvVVVVVVVVvvvvvvvvvvvvvVV..........................................Vv
      vvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvVVV.....................................VVvv
      vvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvVVVVVV.............................VVvvvv
      vvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvVV.......................VVVVvvvvvv
      vvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvVV.................VVVVvvvvvvvvvv
      vvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvV..............VVvvvvvvvvvvvvvv
      vvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvVV..........VVvvvvvvvvvvvvvvvv
      vvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvVV.......Vvvvvvvvvvvvvvvvvvv
      vvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvVVVVVVVvvvvvvvvvvvvvvvvvvv
      vvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvv
      vvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvv
    ])

    PRAIRIE = Sprites::Sprite.new(name: "prairie", label: "Prairie", rows: %w[
      ..y...y......y..........y.......................................
      ..yQQQQQQQQ..y.....y....y.......................................
      QQQqqqqqqqqQQQQQQQQQQQQQQQQQQ.................y..........y......
      qqqqqqqqqqqqqqqqqqqqqqqqqqqqqQQQy..y.........yy..........yy..QQQ
      qqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqQQQy.......QQQQQQQQQQQQQQQQQQqqq
      qqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqQQQQQQQQqqqqqqqqqqqqqqqqqqqqq
      qqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqq
      qqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqq
      qqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqq
    ])

    RIDER = Sprites::Sprite.new(name: "rider", label: "Rider on horseback", rows: %w[
      ........kk..........
      .......krrk.........
      .......kkrr.........
      .......ksss.......k.
      .......ksssr....kkO.
      ........sss.r..kkOOk
      ...kk.uUumuUOOOkOOOO
      ..kkOOOOOmOOOOOOOO.O
      ..k.OOOOOmOOOOOOO...
      ..k.OOOOOOOOOOOOO...
      ....OO.OO....OO.OO..
      ....O...O....O...O..
      ....O...O....O...O..
      ....k...k....k...k..
    ])

    FORT = Sprites::Sprite.new(name: "fort", label: "Fort", rows: %w[
      ....................kff.....
      ....................kfff....
      ....................k.......
      ..................BBBBBB....
      ..................BbbbbB....
      ..................BbffbB....
      .b.b.b.b.b.b.b.b..BbbbbB.b.b
      bbbbbbbbbbbbbbbbbbBbbbbBbbbb
      bBbBbBbBbBbBbBbBbBBbkkbBbBbB
      bBbBbBbBkkkkbBbBbBBbbbbBbBbB
      bBbBbBbBkkkkbBbBbBBbbbbBbBbB
      bBbBbBbBkBBkbBbBbBBbbbbBbBbB
      bBbBbBbBkkkkbBbBbBBbbbbBbBbB
      BBBBBBBBkkkkBBBBBBBBBBBBBBBB
    ])

    TOWN = Sprites::Sprite.new(name: "town", label: "Small town", rows: %w[
      ....w...........................
      ...www..........................
      ....w...........................
      ...BBB..........................
      ...BpB.........bbbbbbbb.........
      ..BBBBB........bhhhhhhb.........
      .BBBBBBB.......bbbbbbbb.....B...
      .ppppppp.......bffbbffb....BBB..
      .pfpppfp.......bffbbffb...BBBBB.
      .pfpppfp.......bbbbbbbb..BBBBBBB
      .ppppppp.......bbbbbbbb...mmmmm.
      .pppkppp.......bffbkkfb...mfmfm.
      .pppkppp.......bbbbkkbb...mmkmm.
      .pppkppp.......bbbbkkbb...mmkmm.
    ])

    ALL = [MOON, HILLS, PRAIRIE].freeze
    PROPS = { "riders" => RIDER, "fort" => FORT, "town" => TOWN }.freeze

    STARFIELDS = {
      "stars-far" => Starfield.new(width: 1280, height: 800, count: 200, seed: 1843, bright_share: 0.03),
      "stars-near" => Starfield.new(width: 1531, height: 947, count: 30, seed: 1869, bright_share: 0.6)
    }.freeze

    IMAGES = ALL.to_h { |sprite| [sprite.name, sprite] }.merge(STARFIELDS).freeze

    CSS = ":root { #{IMAGES.map { |name, image| %(--scenery-#{name}: url("#{image.to_data_uri}");) }.join(' ')} }".freeze

    FRONTIER_HTML = <<~HTML.chomp.freeze
      <div class="frontier" aria-hidden="true">
        <template id="frontier-props">#{PROPS.map { |name, sprite| %(<div class="prop prop--#{name}" data-prop="#{name}">#{sprite.to_svg}</div>) }.join}</template>
      </div>
    HTML
  end
end
