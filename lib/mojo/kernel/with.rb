module Kernel
  private

  def with(o, &block)
    o.tap &block
  end
end
