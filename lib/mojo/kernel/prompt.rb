module Kernel
  CONVERSIONS = %i(to_i to_f to_r to_sym to_c)

  private

  def prompt(text = '', conversion = nil)
    print text unless text.empty?
    input = gets.chomp
    CONVERSIONS.include?(conversion) ? input.send(conversion) : input
  end
end
