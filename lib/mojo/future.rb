# frozen_string_literal: true

module Mojo
  class Future < Thread
    def self.all(futures)
      Future { futures.map(&:value) }
    end

    def to_s
      case status
      when nil
        "#<#{self.class} (errored)>"
      when false
        "#<#{self.class} value=#{value}>"
      else
        "#<#{self.class} (incomplete)>"
      end
    end
  end

  def self.Future(&block)
    Future.start(&block)
  end
end
