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
        lines = ["#{track.id}: #{track.name} [#{track.status}]"]
        lines += track.phases.map { |phase| "  [#{phase.status}] #{phase.key} #{phase.title}" }
        lines += track.plans.map { |plan| "  plan: #{plan}" }
        lines.join("\n")
      end
    end
  end
end
