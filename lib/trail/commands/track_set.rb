module Trail
  module Commands
    class TrackSet
      include Mutation

      USAGE = "track set ID [--name NAME] [--status active|parked|done] [--repo R]... [--plan PATH]..."

      def self.build(argv, context)
        positionals, options = Arguments.parse(argv, USAGE, arity: 1) do |opts, parsed|
          opts.on("--name NAME") { |value| parsed[:name] = value }
          opts.on("--status STATUS") { |value| parsed[:status] = value }
          opts.on("--repo REPO") { |value| (parsed[:repos] ||= []) << value }
          opts.on("--plan PATH") { |value| (parsed[:plans] ||= []) << PlanPath.normalize(value) }
        end
        raise Error, "nothing to change; pass --name, --status, --repo or --plan" if options.empty?

        new(id: positionals.first, now: context.now, **options)
      end

      def initialize(id:, now:, name: nil, status: nil, repos: [], plans: [])
        @id = id
        @now = now
        @name = name
        @status = status
        @repos = repos
        @plans = plans
      end

      def call(board)
        track = board.track!(@id)
        track.name = @name if @name
        track.status = @status if @status
        track.add_repos(@repos)
        track.add_plans(@plans)
        track.touch(@now.call)
        "#{track.id}: #{track.name} [#{track.status}]"
      end
    end
  end
end
