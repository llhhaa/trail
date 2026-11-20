module Trail
  class Renderer
    ESCAPES = { "&" => "&amp;", "<" => "&lt;", ">" => "&gt;", '"' => "&quot;", "'" => "&#39;" }.freeze
    STYLES = <<~CSS.freeze
      body { font-family: ui-monospace, monospace; margin: 2rem; background: #fff; color: #222; }
      .track { border: 1px solid #999; border-radius: 8px; padding: 1rem; margin-bottom: 1.5rem; }
      .phases { display: flex; flex-wrap: wrap; align-items: flex-end; gap: 0.5rem; list-style: none; padding: 0; }
      .phase { border: 1px solid #555; border-radius: 6px; padding: 0.5rem 0.75rem; text-align: center; }
      .phase + .phase::before { content: "→ "; }
      .phase--done { opacity: 0.6; }
      .wagon { display: block; font-size: 0.8rem; }
    CSS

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
        #{tracks_html(board.tracks)}
        </body>
        </html>
      HTML
    end

    private

    def tracks_html(tracks)
      return "  <p>No tracks yet.</p>" if tracks.empty?

      tracks.map { |track| track_html(track) }.join("\n")
    end

    def track_html(track)
      <<~HTML.chomp
        <section class="track track--#{h(track.status)}" id="track-#{h(track.id)}">
          <h2>#{h(track.name)}</h2>
          <ol class="phases">
        #{track.phases.map { |phase| phase_html(phase) }.join("\n")}
          </ol>
        </section>
      HTML
    end

    def phase_html(phase)
      wagon = phase.active? ? %(<span class="wagon" data-wagon>[wagon]</span>) : ""
      <<~HTML.chomp
        <li class="phase phase--#{h(phase.status)}" data-key="#{h(phase.key)}">#{wagon}
          <strong>Phase #{h(phase.key)}</strong><br>#{h(phase.title)}
        </li>
      HTML
    end

    def h(value)
      value.to_s.gsub(/[&<>"']/, ESCAPES)
    end
  end
end
