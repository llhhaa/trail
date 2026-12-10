module Trail
  module Commands
    class TrackAdd
      include Mutation

      USAGE = "track add ID --name NAME [--route main|cutoff] [--repo R]... [--plan PATH]..."

      def self.build(argv, context)
        positionals, options = Arguments.parse(argv, USAGE, arity: 1) do |opts, parsed|
          opts.on("--name NAME") { |value| parsed[:name] = value }
          opts.on("--route ROUTE") { |value| parsed[:route] = value }
          opts.on("--repo REPO") { |value| (parsed[:repos] ||= []) << value }
          opts.on("--plan PATH") { |value| (parsed[:plans] ||= []) << PlanPath.normalize(value) }
        end
        new(id: positionals.first, now: context.now, **options)
      end

      def initialize(id:, now:, name: nil, route: "main", repos: [], plans: [])
        @id = id
        @now = now
        @name = name
        @route = route
        @repos = repos
        @plans = plans
      end

      def call(board)
        track = Track.new(id: @id, name: @name, route: @route, repos: @repos.uniq, plans: @plans.uniq)
        track.touch(@now.call)
        board.add_track(track)
        "added track #{track.id} (#{track.name})"
      end
    end
  end
end
