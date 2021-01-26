# frozen_string_literal: true

module Kernel
  delegate :ruby_version, to: :Mojo
  delegate :chuck, to: :"Mojo::Chucker"

  def dev_null
    Mojo::DevNull
  end
end
