# frozen_string_literal: true

module Kernel
  CONVERSIONS = [%i[to_i to_f to_r to_sym to_c]].freeze

  private

  def prompt(text = '', conversion = nil)
    print text unless text.empty?
    input = gets.chomp
    CONVERSIONS.include?(conversion) ? input.__send__(conversion) : input
  end
end
