module Trail
  class Renderer
    include Html

    ASSETS = File.expand_path('assets', __dir__)
    STYLES = File.read(File.join(ASSETS, 'trail.css')).freeze
    SCRIPTS = %w[auto_refresh.js relative_time.js trail_rows.js frontier.js remembered_details.js toc.js].map do |name|
      File.read(File.join(ASSETS, name))
    end.join.freeze
    FONTS = 'https://fonts.googleapis.com/css2?family=Press+Start+2P&family=VT323&display=swap'.freeze
    GROUP_HEADINGS = { 'active' => 'On the trail', 'parked' => 'Camped', 'done' => 'Arrived' }.freeze
    ROUTE_HEADINGS = { 'main' => 'Main roads', 'cutoff' => 'Passes & cutoffs' }.freeze

    def call(board)
      <<~HTML
        <!doctype html>
        <html lang="en">
        <head>
          <meta charset="utf-8">
          <meta name="viewport" content="width=device-width, initial-scale=1">
          <noscript><meta http-equiv="refresh" content="30"></noscript>
          <title>Trail</title>
          <link rel="icon" type="image/svg+xml" href="#{Sprites::OX.to_data_uri}">
          <link rel="preconnect" href="https://fonts.googleapis.com">
          <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
          <link rel="stylesheet" href="#{FONTS}">
          <style>#{Scenery::CSS}
        #{STYLES}</style>
        </head>
        <body>
          <main>
          <h1>Trail</h1>
        #{board_html(board.tracks)}
          </main>
        #{TocHtml.new(board.tracks)}
        #{Scenery::FRONTIER_HTML}
          <script>#{SCRIPTS}</script>
        </body>
        </html>
      HTML
    end

    private

    def board_html(tracks)
      return %(  <p class="empty">No tracks yet. Add one with <code>~/bin/trail track add</code>.</p>) if tracks.empty?

      by_status = tracks.group_by(&:status)
      [
        on_the_trail_html(by_status['active']),
        group_html('parked', by_status['parked']),
        arrived_html(by_status['done'])
      ].compact.join("\n")
    end

    def on_the_trail_html(tracks)
      return unless tracks

      by_route = tracks.group_by(&:route)
      <<~HTML.chomp
        <section class="group">
          <h2>#{h(GROUP_HEADINGS.fetch('active'))}</h2>
        #{Track::ROUTES.filter_map { |route| route_html(route, by_route[route]) }.join("\n")}
        </section>
      HTML
    end

    def route_html(route, tracks)
      return unless tracks

      <<~HTML.chomp
        <section class="route route--#{h(route)}">
          <h3>#{h(ROUTE_HEADINGS.fetch(route))}</h3>
        #{tracks.map { |track| TrackHtml.new(track, heading: 'h4') }.join("\n")}
        </section>
      HTML
    end

    def group_html(status, tracks)
      return unless tracks

      <<~HTML.chomp
        <section class="group">
          <h2>#{h(GROUP_HEADINGS.fetch(status))}</h2>
        #{tracks.map { |track| TrackHtml.new(track) }.join("\n")}
        </section>
      HTML
    end

    def arrived_html(tracks)
      return unless tracks

      <<~HTML.chomp
        <details class="group group--arrived" id="arrived">
          <summary>#{h(GROUP_HEADINGS.fetch('done'))} (#{tracks.size})</summary>
        #{tracks.map { |track| TrackHtml.new(track) }.join("\n")}
        </details>
      HTML
    end
  end
end
