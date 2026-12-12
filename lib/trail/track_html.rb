module Trail
  class TrackHtml
    include Html

    def initialize(track, heading: 'h3')
      @track = track
      @heading = heading
    end

    def to_s
      <<~HTML.chomp
        <section class="track track--#{h(track.status)}" id="track-#{h(track.id)}">
          <header class="track-head">
            <#{heading}>#{h(track.name)}</#{heading}>#{progress_html}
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

    attr_reader :track, :heading

    def progress_html
      return '' if track.planned_phases.empty?

      %(\n    <p class="progress">#{track.done_phases.size} of #{track.planned_phases.size} done</p>)
    end

    def note_html
      return '' unless track.note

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
            <div class="sprite-slot">#{svgs(Skin.camp_sprites)}</div>
            <p class="phase-key">#{say(:camp)}</p>
          </div>
        </li>
      HTML
    end

    def phase_html(phase)
      status = PhaseStatus.for(phase.status)
      <<~HTML.chomp
        <li class="phase #{h(status.modifier)}" data-key="#{h(phase.key)}">
          <div class="landmark">
            <div class="sprite-slot">#{svgs(status.sprites)}</div>
            <p class="phase-key">Phase #{h(phase.key)}</p>#{status_word_html(status)}
            <p class="phase-title">#{breakable(phase.title)}</p>#{prs_html(phase.prs)}
          </div>
        </li>
      HTML
    end

    def svgs(sprites)
      sprites.map(&:to_svg).join
    end

    def status_word_html(status)
      return '' unless status.word

      %(\n    <p class="phase-status">#{h(status.word)}</p>)
    end

    def prs_html(prs)
      return '' if prs.empty?

      links = prs.map { |pr| %(<a href="#{h(pr.url)}">#{h(pr.label)}</a>) }
      %(\n    <p class="prs">#{links.join(' ')}</p>)
    end
  end
end
