# frozen_string_literal: true

module Mojo
  # A sentinel for "already shown". +shout+ returns this class when called
  # from Pry, so a Pry print hook can recognise it and skip echoing the value
  # the shout box has just displayed. Instances answer every message with
  # themselves.
  class DevNull < BasicObject
    def new
      self
    end

    private

    def respond_to_missing?(*)
      true
    end

    def method_missing(*)
      self
    end
  end
end
