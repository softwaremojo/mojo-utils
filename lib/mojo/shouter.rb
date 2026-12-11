# frozen_string_literal: true

require "mojo/shouter/shout"

module Mojo
  module Shouter
    def out(*, &)
      Shout.out self, *, &
    end
    alias shout out
  end
end

Delegator.include Mojo::Shouter
Object.include    Mojo::Shouter
