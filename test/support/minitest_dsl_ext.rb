# frozen_string_literal: true

module Kernel
  private

  def context(desc, *additional_desc, &block)
    stack = Minitest::Spec.describe_stack
    name = [stack.last, desc, *additional_desc].compact.join(' ')
    sclas = stack.last || if self.class == Class && is_a?(Minitest::Spec::DSL)
                            self
                          else
                            Minitest::Spec.spec_type desc, *additional_desc
                          end

    cls = sclas.create name, desc

    stack.push cls
    cls.class_eval(&block)
    stack.pop
    cls
  end
end
