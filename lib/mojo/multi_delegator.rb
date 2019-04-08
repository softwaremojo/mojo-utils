# frozen_string_literal: true

class MultiDelegator
  def self.delegate(*methods)
    Class.new do
      def initialize(*targets)
        @targets = targets
      end

      methods.each do |m|
        define_method(m) do |*args|
          @targets.map { |t| t.__send__(m, *args) }
        end
      end

      class << self
        alias_method :to, :new
      end
    end
  end
end
