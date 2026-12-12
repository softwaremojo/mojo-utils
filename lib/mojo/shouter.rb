# frozen_string_literal: true

require 'mojo/shouter/shout'

module Mojo
  # +shout+ prints a value in a box with its class and the file, line and
  # method that shouted it. Debug output stands out in a noisy log or test run,
  # and the footer tells you where to find the call and remove it.
  #
  # It returns the value, so it can go in the middle of an expression:
  # +total = order.items.shout.sum(&:price)+.
  module Shouter
    def out(...)
      Shout.out(self, ...)
    end
    alias shout out
  end
end

Delegator.include Mojo::Shouter
Object.include    Mojo::Shouter
