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

    ALL = [MOON, HILLS, PRAIRIE].freeze

    CSS = ":root { #{ALL.map { |sprite| %(--scenery-#{sprite.name}: url("#{sprite.to_data_uri}");) }.join(' ')} }".freeze
  end
end
