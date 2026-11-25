module Trail
  class TocHtml
    include Html

    def initialize(tracks)
      @by_status = tracks.group_by(&:status)
    end

    def to_s
      return '' if by_status.empty?

      <<~HTML.chomp
        <nav class="toc" aria-label="Tracks">
          <h2>Tracks</h2>
        #{[group_html('active'), group_html('parked'), arrived_html].compact.join("\n")}
        </nav>
      HTML
    end

    private

    attr_reader :by_status

    def group_html(status)
      tracks = by_status[status]
      return unless tracks

      <<~HTML.chomp
        <p class="toc-group">#{h(Renderer::GROUP_HEADINGS.fetch(status))}</p>
          <ol class="toc-tracks toc-tracks--#{h(status)}">
        #{tracks.map { |track| link_html(track) }.join("\n")}
          </ol>
      HTML
    end

    def link_html(track)
      %(    <li><a href="#track-#{h(track.id)}">#{breakable(track.name)}#{progress_html(track)}</a></li>)
    end

    def progress_html(track)
      return '' if track.planned_phases.empty?

      %( <span class="toc-progress">#{track.done_phases.size}/#{track.planned_phases.size}</span>)
    end

    def arrived_html
      tracks = by_status['done']
      return unless tracks

      %(  <p class="toc-group"><a href="#arrived">#{h(Renderer::GROUP_HEADINGS.fetch('done'))} (#{tracks.size})</a></p>)
    end
  end
end
