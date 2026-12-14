module Trail
  class Renderer
    include Html

    THEME_BOOT = Assets.read('theme_boot.js')
    STYLES = [Assets.read('base.css'), *Skin::ALL.map(&:css)].join("\n").freeze
    SCRIPTS = [
      Assets.read(*%w[auto_refresh.js relative_time.js trail_path.js remembered_details.js toc.js theme_toggle.js]),
      *Skin::ALL.map(&:scripts)
    ].join("\n").freeze
    DECORATIONS = Skin::ALL.map(&:decoration_html).reject(&:empty?).join("\n").freeze
    MASTHEAD_ART = Skin::ALL.map(&:masthead_html).join.freeze
    EMPTY_ART = Skin::ALL.map(&:empty_html).join.freeze
    PAVINGS = %(<svg class="pavings" aria-hidden="true" width="0" height="0"><defs>#{Skin::ALL.map { |skin| skin.paving.to_pattern }.join}</defs></svg>).freeze

    def call(board)
      <<~HTML
        <!doctype html>
        <html lang="en" data-theme="#{h(Skin::DEFAULT_THEME)}" data-themes="#{h(Skin::THEMES.join(' '))}">
        <head>
          <meta charset="utf-8">
          <meta name="viewport" content="width=device-width, initial-scale=1">
          <script>#{THEME_BOOT}</script>
          <noscript><meta http-equiv="refresh" content="30"></noscript>
          <title>Trail</title>
          <link rel="icon" type="image/svg+xml" href="#{Sprites::OX.to_data_uri}">
          <link rel="preconnect" href="https://fonts.googleapis.com">
          <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
          <link rel="stylesheet" href="#{Skin.fonts_url}">
          <style>#{STYLES}</style>
        </head>
        <body>
          <aside class="sidebar">
        #{theme_toggle_html}
        #{TocHtml.new(board.tracks)}
          </aside>
          <main>
          <header class="masthead">
            <h1>Trail</h1>
            #{MASTHEAD_ART}
          </header>
        #{board_html(board.tracks)}
          </main>
        #{DECORATIONS}
        #{PAVINGS}
          <script>#{SCRIPTS}</script>
        </body>
        </html>
      HTML
    end

    private

    def theme_toggle_html
      buttons = Skin::THEMES.map do |theme|
        pressed = theme == Skin::DEFAULT_THEME
        %(      <button type="button" data-theme-choice="#{h(theme)}" aria-pressed="#{pressed}" title="#{h(theme.capitalize)}">) +
          %(#{Sprites::THEME_ICONS.fetch(theme).to_svg(scale: 2)}</button>)
      end

      [%(    <div class="theme-toggle" role="group" aria-label="View">), *buttons, '    </div>'].join("\n")
    end

    def board_html(tracks)
      return empty_board_html if tracks.empty?

      by_status = tracks.group_by(&:status)
      [
        on_the_trail_html(by_status['active']),
        group_html('parked', by_status['parked']),
        arrived_html(by_status['done'])
      ].compact.join("\n")
    end

    def empty_board_html
      <<~HTML.chomp
          <div class="empty-board">#{EMPTY_ART}
            <p class="empty">#{say(:empty)} Add one with <code>~/bin/trail track add</code>.</p>
          </div>
      HTML
    end

    def on_the_trail_html(tracks)
      return unless tracks

      by_route = tracks.group_by(&:route)
      <<~HTML.chomp
        <section class="group group--active">
          <h2>#{say(:active)}</h2>
        #{Track::ROUTES.filter_map { |route| route_html(route, by_route[route]) }.join("\n")}
        </section>
      HTML
    end

    def route_html(route, tracks)
      return unless tracks

      <<~HTML.chomp
        <section class="route route--#{h(route)}">
          <h3>#{say(route)}</h3>
        #{tracks.map { |track| TrackHtml.new(track, heading: 'h4') }.join("\n")}
        </section>
      HTML
    end

    def group_html(status, tracks)
      return unless tracks

      <<~HTML.chomp
        <section class="group group--#{h(status)}">
          <h2>#{say(status)}</h2>
        #{tracks.map { |track| TrackHtml.new(track) }.join("\n")}
        </section>
      HTML
    end

    def arrived_html(tracks)
      return unless tracks

      <<~HTML.chomp
        <details class="group group--arrived" id="arrived">
          <summary>#{say(:done)} (#{tracks.size})</summary>
        #{tracks.map { |track| TrackHtml.new(track) }.join("\n")}
        </details>
      HTML
    end
  end
end
