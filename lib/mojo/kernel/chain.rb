# frozen_string_literal: true

module Kernel
  private

  def chain(*funcs)
    lambda do |x|
      funcs.inject x do |val, func|
        func.is_a?(Proc) ? func.call(val) : val.__send__(func)
      end
    end
  end
end
