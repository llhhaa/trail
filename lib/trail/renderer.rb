module Trail
  class Renderer
    include Html

    ASSETS = File.expand_path("assets", __dir__)
    STYLES = File.read(File.join(ASSETS, "trail.css")).freeze
    SCRIPTS = %w[relative_time.js trail_rows.js frontier.js].map { |name| File.read(File.join(ASSETS, name)) }.join.freeze
    FONTS = "https://fonts.googleapis.com/css2?family=Press+Start+2P&family=VT323&display=swap".freeze

    def call(board)
      <<~HTML
        <!doctype html>
        <html lang="en">
        <head>
          <meta charset="utf-8">
          <meta name="viewport" content="width=device-width, initial-scale=1">
          <meta http-equiv="refresh" content="30">
          <title>Trail</title>
          <link rel="preconnect" href="https://fonts.googleapis.com">
          <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
          <link rel="stylesheet" href="#{FONTS}">
          <style>#{Scenery::CSS}
        #{STYLES}</style>
        </head>
        <body>
          <h1>Trail</h1>
        #{board_html(board.tracks)}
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
        group_html("On the trail", by_status["active"]),
        group_html("Camped", by_status["parked"]),
        arrived_html(by_status["done"])
      ].compact.join("\n")
    end

    def group_html(heading, tracks)
      return unless tracks

      <<~HTML.chomp
        <section class="group">
          <h2>#{h(heading)}</h2>
        #{tracks.map { |track| TrackHtml.new(track) }.join("\n")}
        </section>
      HTML
    end

    def arrived_html(tracks)
      return unless tracks

      <<~HTML.chomp
        <details class="group group--arrived">
          <summary>Arrived (#{tracks.size})</summary>
        #{tracks.map { |track| TrackHtml.new(track) }.join("\n")}
        </details>
      HTML
    end
  end
end
