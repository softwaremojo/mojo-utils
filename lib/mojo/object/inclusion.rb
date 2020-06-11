# frozen_string_literal: true

module Mojo
  module Object
    module Inclusion
      def in?(other)
        other.include? self
      rescue NoMethodError
        raise ArgumentError, 'The parameter passed to #in? must respond to #include?'
      end
    end
  end

  maybe_include Object::Inclusion
end
