module Trail
  module Fields
    module_function

    def record(value, name)
      return value if value.is_a?(Hash)

      raise TypeError, "#{name} must be an object, got #{value.inspect}"
    end

    def list(value, name)
      return value if value.is_a?(Array)

      raise TypeError, "#{name} must be a list, got #{value.inspect}"
    end
  end
end
