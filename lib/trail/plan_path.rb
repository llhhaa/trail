module Trail
  module PlanPath
    module_function

    def normalize(path, home: Dir.home)
      expanded = File.expand_path(path)
      raise Error, "plan #{path} doesn't exist" unless File.file?(expanded)

      expanded.start_with?("#{home}/") ? expanded.sub(home, "~") : expanded
    end
  end
end
