module Trail
  module Commands
    class PhaseRm
      include TrackMutation

      USAGE = "phase rm TRACK KEY"

      def self.build(argv, context)
        positionals, = Arguments.parse(argv, USAGE, arity: 2)
        track_id, key = positionals
        new(track_id: track_id, key: key, now: context.now)
      end

      def initialize(track_id:, key:, now:)
        @track_id = track_id
        @key = key
        @now = now
      end

      def apply(track, _time)
        phase = track.remove_phase(@key)
        "removed phase #{phase.key} (#{phase.title}) from #{track.id}"
      end
    end
  end
end
