module Trail
  # One look for the board. A skin owns the themes it serves, its fonts, CSS, decoration and scripts.
  class Skin
    attr_reader :name, :themes, :fonts, :css, :decoration_html, :scripts

    def initialize(name:, themes:, fonts:, css:, decoration_html: '', scripts: '')
      @name = name
      @themes = themes.freeze
      @fonts = fonts.freeze
      @css = css
      @decoration_html = decoration_html
      @scripts = scripts
    end

    PIONEER = new(
      name: 'pioneer',
      themes: %w[pioneer],
      fonts: %w[Press+Start+2P VT323],
      css: "#{Scenery::CSS}\n#{Assets.read('pioneer.css')}".freeze,
      decoration_html: Scenery::FRONTIER_HTML,
      scripts: Assets.read('frontier.js')
    )

    GUIDE = new(
      name: 'guide',
      themes: %w[night paper],
      fonts: %w[Anton IBM+Plex+Mono:wght@400;600 IBM+Plex+Sans:wght@400;600],
      css: Assets.read('guide.css')
    )

    ALL = [PIONEER, GUIDE].freeze
    THEMES = ALL.flat_map(&:themes).freeze
    DEFAULT_THEME = 'night'.freeze

    def self.fonts_url
      families = ALL.flat_map(&:fonts).sort.map { |family| "family=#{family}" }
      "https://fonts.googleapis.com/css2?#{families.join('&')}&display=swap"
    end
  end
end
