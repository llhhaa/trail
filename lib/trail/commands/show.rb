module Trail
  module Commands
    class Show
      USAGE = "show [TRACK]"

      def self.build(argv, _context)
        positionals, = Arguments.parse(argv, USAGE, arity: 0..1)
        new(track_id: positionals.first)
      end

      def initialize(track_id: nil)
        @track_id = track_id
      end

      def run(store)
        tracks = selected_tracks(store.read)
        return "no tracks" if tracks.empty?

        tracks.map { |track| block(track) }.join("\n\n")
      end

      private

      def selected_tracks(board)
        return [board.track!(@track_id)] if @track_id

        board.tracks.reject { |track| track.status == "done" }
      end

      def block(track)
        lines = ["#{track.id}: #{track.name} [#{track.status_label}] updated #{date(track.updated_at)}"]
        lines << "  note: #{track.note} (#{date(track.note_at)})" if track.note
        lines += track.phases.map { |phase| "  #{phase_line(phase)}" }
        lines << "  repos: #{track.repos.join(', ')}" if track.repos.any?
        lines += track.plans.map { |plan| "  plan: #{plan}" }
        lines.join("\n")
      end

      def phase_line(phase)
        line = "[#{phase.status}] #{phase.key} #{phase.title}"
        phase.prs.empty? ? line : "#{line} (#{phase.prs.map(&:label).join(', ')})"
      end

      def date(timestamp)
        timestamp.to_s[0, 10]
      end
    end
  end
end
