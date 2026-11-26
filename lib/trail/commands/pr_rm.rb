module Trail
  module Commands
    class PrRm
      include TrackMutation

      USAGE = "pr rm TRACK KEY URL"

      def self.build(argv, context)
        positionals, = Arguments.parse(argv, USAGE, arity: 3)
        track_id, key, url = positionals
        new(track_id: track_id, key: key, pr: PrRef.parse(url), now: context.now)
      end

      def initialize(track_id:, key:, pr:, now:)
        @track_id = track_id
        @key = key
        @pr = pr
        @now = now
      end

      def apply(track, _time)
        phase = track.phase!(@key)
        phase.remove_pr(@pr)
        "removed #{@pr.label} from #{track.id} phase #{phase.key}"
      end
    end
  end
end
