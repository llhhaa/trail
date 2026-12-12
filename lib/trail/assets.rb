module Trail
  module Assets
    DIR = File.expand_path('assets', __dir__)

    def self.read(*names)
      names.map { |name| File.read(File.join(DIR, name)) }.join("\n").freeze
    end
  end
end
