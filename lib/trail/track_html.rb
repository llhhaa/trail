module Trail
  class TrackHtml
    include Html

    def initialize(track)
      @track = track
    end

    def to_s
      <<~HTML.chomp
        <section class="track track--#{h(track.status)}" id="track-#{h(track.id)}">
          <header class="track-head">
            <h3>#{h(track.name)}</h3>#{progress_html}
            <p class="updated">Updated #{relative_time(track.updated_at)}</p>
          </header>
        #{note_html}
          <ol class="phases">
        #{trail_items.join("\n")}
          </ol>
        </section>
      HTML
    end

    private

    attr_reader :track

    def progress_html
      planned = track.phases.reject { |phase| phase.status == "skipped" }
      return "" if planned.empty?

      done = planned.count { |phase| phase.status == "done" }
      %(\n    <p class="progress">#{done} of #{planned.size} done</p>)
    end

    def note_html
      return "" unless track.note

      %(  <p class="note">#{h(track.note)} <span class="note-at">(#{relative_time(track.note_at)})</span></p>)
    end

    def trail_items
      items = track.phases.map { |phase| phase_html(phase) }
      index = waiting_index
      index ? items.insert(index, camp_html) : items
    end

    def waiting_index
      return if track.phases.any?(&:active?)

      track.phases.index { |phase| %w[todo blocked].include?(phase.status) }
    end

    def camp_html
      <<~HTML.chomp
        <li class="camp">
          <div class="campsite">
            <div class="sprite-slot">#{Sprites::WAITING.to_svg}</div>
            <p class="phase-key">Waiting</p>
          </div>
        </li>
      HTML
    end

    def phase_html(phase)
      <<~HTML.chomp
        <li class="phase phase--#{h(phase.status)}" data-key="#{h(phase.key)}">
          <div class="landmark">
            <div class="sprite-slot">#{Sprites.for(phase.status).to_svg}</div>
            <p class="phase-key">Phase #{h(phase.key)}</p>
            <p class="phase-title">#{breakable(phase.title)}</p>#{prs_html(phase.prs)}
          </div>
        </li>
      HTML
    end

    def prs_html(prs)
      return "" if prs.empty?

      links = prs.map { |pr| %(<a href="#{h(pr.url)}">#{h(pr.label)}</a>) }
      %(\n    <p class="prs">#{links.join(' ')}</p>)
    end
  end
end
