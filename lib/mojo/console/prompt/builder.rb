# frozen_string_literal: true

require 'rainbow/refinement'

using Rainbow

module Mojo
  module Console
    module Prompt
      # Builds one prompt line from coloured segments. The block is
      # instance-evaluated so a prompt definition reads as a plain list of
      # segments. Keyword arguments become readers on the builder, which lets
      # the IRB and Pry prompts pass in what they know without a shared
      # signature.
      class Builder
        def self.string(...)
          new(...).to_s
        end

        delegate :to_s, to: :@segments

        def initialize(*args, &)
          params = args.extract_options!

          @context, @nesting, @pry_instance = args

          params.each do |ivar, value|
            instance_variable_set "@#{ivar}", value
            define_singleton_method(ivar) { instance_variable_get "@#{ivar}" }
          end

          instance_eval(&) if block_given?
        end

        def segment(*)
          Segment.new(*).tap do |segment|
            @segments ? @segments << segment : @segments = segment
          end
        end

        def pry_context(*)
          return unless @context and @nesting

          context = Pry.view_clip(@context)
          suffix = @nesting if @nesting.positive?

          segment([context, suffix], *)
        end

        def pry_input_counter(*)
          return unless @pry_instance

          segment(['pry', pry_input_count], *)
        end

        def time(*)
          current_time = Time.parse(`date`)
          formatted_time = current_time.strftime('%l:%M:%S%P')

          segment(formatted_time, *)
        end

        private

        # Pry renamed its input history from +input_array+ to +input_ring+;
        # supporting both keeps the counter working across Pry versions.
        def pry_input_count
          return unless @pry_instance

          method = @pry_instance.respond_to?(:input_ring) ? :input_ring : :input_array
          @pry_instance.__send__(method).count
        end

        # One coloured block of the prompt. Segments form a linked list because
        # each separator arrow is drawn in its own segment's background over
        # the next segment's background, so a segment can't render without
        # knowing its neighbour.
        class Segment
          # Powerline's solid right arrow (U+E0B0).
          SEPARATOR = ''

          attr_reader :content, :colour, :background

          # Without a colour, the content renders as blanks of the same width.
          # Continuation prompts use that to keep multi-line input aligned under
          # the first line without repeating its text.
          def initialize(content = nil, colour = nil, background = nil)
            content =
              case content
              when Array then content.compact.join(':')
              else            content.to_s
              end

            @content = colour ? content : ' ' * content.size
            @colour = colour
            @background = background
            @next = nil
          end

          def <<(segment)
            @next ? @next << segment : @next = segment
          end

          def to_s
            str =
              if content.size.positive?
                background_colour = background || :black
                next_colour = @next ? @next.background || :black : nil

                content_colours = { fg: colour, bg: background_colour }
                separator_colours = { fg: background_colour, bg: next_colour }

                rendered_content = content_colours.inject(" #{content} ", &maybe_colour)
                rendered_separator = separator_colours.inject(SEPARATOR, &maybe_colour)
                rendered_content + rendered_separator
              end

            "#{str}#{@next || ' '}"
          end

          private

          def maybe_colour
            lambda { |str, (type, colour)|
              colour ? str.public_send(type, colour) : str
            }
          end
        end
      end
    end
  end
end
