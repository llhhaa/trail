module Trail
  # One look for the board. A skin owns the themes it serves, its fonts, CSS, scripts, sprites and decorations.
  class Skin
    attr_reader :name, :themes, :fonts, :css, :decoration_html, :masthead_html, :empty_html, :scripts, :camp_sprite, :paving

    def initialize(name:, themes:, fonts:, css:, decoration_html: '', masthead_html: '', empty_html: '',
                   scripts: '', sprites: {}, camp_sprite: nil, paving: nil)
      @name = name
      @themes = themes.freeze
      @fonts = fonts.freeze
      @css = css
      @decoration_html = decoration_html
      @masthead_html = masthead_html
      @empty_html = empty_html
      @scripts = scripts
      @sprites = sprites.freeze
      @camp_sprite = camp_sprite
      @paving = paving
    end

    def sprite_for(status)
      sprites[status]
    end

    PIONEER = new(
      name: 'pioneer',
      themes: %w[pioneer],
      fonts: %w[Press+Start+2P VT323],
      css: "#{Scenery::CSS}\n:root { --paving: url(\"#{Paving::DIRT.to_data_uri}\"); }\n#{Assets.read('pioneer.css')}".freeze,
      decoration_html: Scenery::FRONTIER_HTML,
      scripts: Assets.read('frontier.js'),
      sprites: Sprites::BY_STATUS,
      camp_sprite: Sprites::WAITING,
      paving: Paving::DIRT
    )

    GUIDE = new(
      name: 'guide',
      themes: %w[night paper],
      fonts: %w[Anton IBM+Plex+Mono:wght@400;600 IBM+Plex+Sans:wght@400;600],
      css: Assets.read('guide.css'),
      masthead_html: Facade::SVG,
      empty_html: Assets.read('sprig.svg'),
      sprites: { 'active' => Sprites::LANTERN_LIT },
      camp_sprite: Sprites::LANTERN_UNLIT,
      paving: Paving::COBBLES
    )

    ALL = [PIONEER, GUIDE].freeze
    THEMES = (GUIDE.themes + PIONEER.themes).freeze
    DEFAULT_THEME = 'night'.freeze

    def self.fonts_url
      families = ALL.flat_map(&:fonts).sort.map { |family| "family=#{family}" }
      "https://fonts.googleapis.com/css2?#{families.join('&')}&display=swap"
    end

    def self.sprites_for(status)
      ALL.filter_map { |skin| skin.sprite_for(status) }
    end

    def self.camp_sprites
      ALL.filter_map(&:camp_sprite)
    end

    private

    attr_reader :sprites
  end
end
