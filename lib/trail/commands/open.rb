module Trail
  module Commands
    class Open
      USAGE = "open"

      def self.build(argv, context)
        Arguments.parse(argv, USAGE, arity: 0)
        new(opener: context.opener)
      end

      def initialize(opener:)
        @opener = opener
      end

      def run(store)
        path = store.render
        raise Error, "couldn't open #{path}" unless @opener.call(path)

        "opened #{path}"
      end
    end
  end
end
