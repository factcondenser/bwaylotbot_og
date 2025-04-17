module FunctionalObject
  extend ActiveSupport::Concern

  class_methods do
    def call(**kwargs)
      new(**kwargs).call
    end

    def attr_internal(*attrs)
      @internal_attrs += attrs

      private attr_reader(*internal_attrs)
    end
  end

  included do
    private_class_method :new

    @internal_attrs = [] unless defined?(@internal_attrs)

    class << self
      define_method(:internal_attrs) do
        @internal_attrs
      end
    end
  end

  def initialize(**kwargs)
    internal_attrs = self.class.internal_attrs
    missing = internal_attrs - kwargs.keys
    unknown = kwargs.keys - internal_attrs
    validate_internal_attrs!(missing, unknown)

    internal_attrs.each do |attr|
      instance_variable_set(:"@#{attr}", kwargs.delete(attr))
    end

    super()
  end

  private

  def validate_internal_attrs!(missing, unknown)
    raise ArgumentError, "missing #{pluralize(missing.count, 'keyword')}: #{missing.map { |v| ":#{v}" }.join(', ')}" if missing.any?
    raise ArgumentError, "unknown #{pluralize(missing.count, 'keyword')}: #{unknown.map { |v| ":#{v}" }.join(', ')}" if unknown.any?
  end
end
