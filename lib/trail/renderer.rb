module Trail
  class Renderer
    include Html

    STYLES = <<~CSS.freeze
      body { font-family: ui-monospace, monospace; margin: 2rem; background: #fff; color: #222; }
      .track { border: 1px solid #999; border-radius: 8px; padding: 1rem; margin-bottom: 1.5rem; }
      .track header { display: flex; justify-content: space-between; align-items: baseline; gap: 1rem; }
      .track h3 { margin: 0; }
      .track--parked { opacity: 0.55; }
      .camped { font-size: 0.75rem; text-transform: uppercase; }
      .updated, .note-at { color: #666; font-size: 0.85rem; }
      .phases { display: flex; flex-wrap: wrap; align-items: flex-end; gap: 0.5rem; list-style: none; padding: 0; }
      .phase { border: 1px solid #555; border-radius: 6px; padding: 0.5rem 0.75rem; text-align: center; }
      .phase + .phase::before { content: "→ "; }
      .phase--done { opacity: 0.6; }
      .phase--skipped { text-decoration: line-through; opacity: 0.4; }
      .wagon { display: block; font-size: 0.8rem; }
    CSS

    RELATIVE_TIME_SCRIPT = <<~JS.freeze
      (() => {
        const format = new Intl.RelativeTimeFormat("en", { numeric: "auto" });
        const units = [["day", 86400], ["hour", 3600], ["minute", 60]];
        document.querySelectorAll("time[data-relative]").forEach((el) => {
          const seconds = (Date.parse(el.dateTime) - Date.now()) / 1000;
          if (Number.isNaN(seconds)) return;
          const [unit, size] = units.find(([, s]) => Math.abs(seconds) >= s) || ["minute", 60];
          el.textContent = format.format(Math.round(seconds / size), unit);
          el.title = el.dateTime;
        });
      })();
    JS

    def call(board)
      <<~HTML
        <!doctype html>
        <html lang="en">
        <head>
          <meta charset="utf-8">
          <meta name="viewport" content="width=device-width, initial-scale=1">
          <meta http-equiv="refresh" content="30">
          <title>Trail</title>
          <style>#{STYLES}</style>
        </head>
        <body>
          <h1>Trail</h1>
        #{board_html(board.tracks)}
          <script>#{RELATIVE_TIME_SCRIPT}</script>
        </body>
        </html>
      HTML
    end

    private

    def board_html(tracks)
      return "  <p>No tracks yet.</p>" if tracks.empty?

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
