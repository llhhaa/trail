module Trail
  module Commands
    class Advance
      include Mutation

      USAGE = "advance TRACK"

      def self.build(argv, context)
        positionals, = Arguments.parse(argv, USAGE, arity: 1)
        new(track_id: positionals.first, now: context.now)
      end

      def initialize(track_id:, now:)
        @track_id = track_id
        @now = now
      end

      def call(board)
        track = board.track!(@track_id)
        finished, started = track.advance
        track.touch(@now.call)
        "#{track.id}: #{[finished_text(finished), started_text(started)].compact.join('; ')}"
      end

      private

      def finished_text(phases)
        return if phases.empty?

        "#{phases.size == 1 ? 'phase' : 'phases'} #{phases.map(&:key).join(', ')} done"
      end

      def started_text(phase)
        phase ? "phase #{phase.key} active" : "no todo phases left"
      end
    end
  end
end
