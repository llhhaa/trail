module Trail
  class TrackHtml
    include Html

    def initialize(track)
      @track = track
    end

    def to_s
      <<~HTML.chomp
        <section class="track track--#{h(track.status)}" id="track-#{h(track.id)}">
          <header>
            <h3>#{h(track.name)}#{camped_label}</h3>
            <p class="updated">updated #{relative_time(track.updated_at)}</p>
          </header>
        #{note_html}
          <ol class="phases">
        #{track.phases.map { |phase| phase_html(phase) }.join("\n")}
          </ol>
        </section>
      HTML
    end

    private

    attr_reader :track

    def camped_label
      track.status == "parked" ? %( <span class="camped">camped</span>) : ""
    end

    def note_html
      return "" unless track.note

      %(  <p class="note">next: #{h(track.note)} <span class="note-at">(#{relative_time(track.note_at)})</span></p>)
    end

    def phase_html(phase)
      wagon = phase.active? ? %(<span class="wagon" data-wagon>[wagon]</span>) : ""
      <<~HTML.chomp
        <li class="phase phase--#{h(phase.status)}" data-key="#{h(phase.key)}">#{wagon}
          <strong>Phase #{h(phase.key)}</strong><br>#{h(phase.title)}#{prs_html(phase.prs)}
        </li>
      HTML
    end

    def prs_html(prs)
      return "" if prs.empty?

      links = prs.map { |pr| %(<a href="#{h(pr.url)}">#{h(pr.label)}</a>) }
      %(<br><span class="prs">#{links.join(' ')}</span>)
    end
  end
end
